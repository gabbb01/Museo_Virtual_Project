import {
  Component,
  ElementRef,
  NgZone,
  OnDestroy,
  OnInit,
  ViewChild,
  computed,
  inject,
  signal
} from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe, DecimalPipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { firstValueFrom, forkJoin } from 'rxjs';
import { CartService } from '../../core/services/cart.service';
import { AuthService } from '../../core/services/auth.service';
import { MuseoApiService } from '../../core/services/api.service';
import {
  HistorialOrdenResponse,
  MetodoPago,
  Moneda,
  OrdenCompraResponse
} from '../../core/models/api.models';

/** Tasa de referencia HNL -> USD usada para pruebas en PayPal Sandbox. */
const TASA_CAMBIO_HNL_USD = 25;

@Component({
  selector: 'app-carrito',
  standalone: true,
  imports: [FormsModule, DatePipe, DecimalPipe, RouterLink],
  templateUrl: './carrito.component.html',
  styleUrl: './carrito.component.css'
})
export class CarritoComponent implements OnInit, OnDestroy {
  readonly cart = inject(CartService);
  readonly auth = inject(AuthService);
  private readonly api = inject(MuseoApiService);
  private readonly zone = inject(NgZone);

  readonly metodosPago = signal<MetodoPago[]>([]);
  readonly monedas = signal<Moneda[]>([]);
  readonly historial = signal<HistorialOrdenResponse[]>([]);
  readonly ordenConfirmada = signal<OrdenCompraResponse | null>(null);
  readonly ordenParaPaypal = signal<HistorialOrdenResponse | null>(null);
  readonly pagoMensaje = signal('');
  readonly infoMsg = signal('');
  readonly saving = signal(false);
  readonly errorMsg = signal('');

  readonly monedaResumen = computed(() => {
    const items = this.cart.items();
    if (items.length === 0) return 'L';
    return items.every((i) => i.moneda === 'USD') ? '$' : 'L';
  });

  readonly totalPaypalUsd = computed(() => {
    const totalUsd = this.cart.items().reduce((sum, item) => {
      const subtotal = item.precio * item.cantidad;
      const impuesto = Math.round(subtotal * 0.15 * 100) / 100;
      const totalItem = subtotal + impuesto;
      return sum + (item.moneda === 'USD' ? totalItem : totalItem / TASA_CAMBIO_HNL_USD);
    }, 0);
    return Math.max(0.01, Math.round(totalUsd * 100) / 100);
  });

  idMetodoPago = 1;
  idMoneda = 1;
  direccionEnvio = '';

  private paypalEl?: HTMLDivElement;
  private paypalRendered = false;
  private paypalRetryTimer?: ReturnType<typeof setTimeout>;
  private paypalRetries = 0;

  private paypalPendingEl?: HTMLDivElement;
  private paypalPendingRenderedForId: number | null = null;
  private paypalPendingRetryTimer?: ReturnType<typeof setTimeout>;
  private paypalPendingRetries = 0;

  @ViewChild('paypalBtnContainer')
  set paypalBtnContainer(el: ElementRef<HTMLDivElement> | undefined) {
    const native = el?.nativeElement;
    if (!native) {
      this.paypalEl = undefined;
      this.paypalRendered = false;
      this.clearRetryTimer('cart');
      return;
    }
    if (this.paypalEl !== native) {
      this.paypalEl = native;
      this.paypalRendered = false;
    }
    this.scheduleRenderCartPaypal();
  }

  @ViewChild('paypalPendingBtnContainer')
  set paypalPendingBtnContainer(el: ElementRef<HTMLDivElement> | undefined) {
    const native = el?.nativeElement;
    if (!native) {
      this.paypalPendingEl = undefined;
      this.paypalPendingRenderedForId = null;
      this.clearRetryTimer('pending');
      return;
    }
    if (this.paypalPendingEl !== native) {
      this.paypalPendingEl = native;
      this.paypalPendingRenderedForId = null;
    }
    this.scheduleRenderPendingPaypal();
  }

  ngOnInit(): void {
    this.api.getMetodosPago().subscribe({
      next: (m) => {
        this.metodosPago.set(m);
        if (m.length > 0) this.idMetodoPago = m[0].idMetodoPago;
      }
    });
    this.api.getMonedas().subscribe({
      next: (mon) => {
        this.monedas.set(mon);
        const preferred = this.monedaResumen() === '$' ? 'USD' : 'HNL';
        const match = mon.find((x) => x.codigo === preferred) ?? mon.find((x) => x.codigo === 'HNL');
        if (match) this.idMoneda = match.idMoneda;
      }
    });
    if (this.auth.isAuthenticated()) {
      this.cargarHistorial();
    }
  }

  ngOnDestroy(): void {
    this.clearRetryTimer('cart');
    this.clearRetryTimer('pending');
  }

  cargarHistorial(): void {
    this.api.getMisOrdenes().subscribe({
      next: (h) => this.historial.set(h)
    });
  }

  calcularUsdOrden(orden: HistorialOrdenResponse): number {
    const usd = orden.moneda === 'USD'
      ? orden.saldoPendiente
      : orden.saldoPendiente / TASA_CAMBIO_HNL_USD;
    return Math.max(0.01, Math.round(usd * 100) / 100);
  }

  abrirPaypalSaldo(orden: HistorialOrdenResponse): void {
    this.errorMsg.set('');
    this.infoMsg.set('');
    this.pagoMensaje.set('');
    this.paypalPendingRenderedForId = null;
    this.ordenParaPaypal.set(orden);
    this.scheduleRenderPendingPaypal();
  }

  cerrarPaypalSaldo(): void {
    this.ordenParaPaypal.set(null);
    this.paypalPendingRenderedForId = null;
    this.clearRetryTimer('pending');
  }

  procesarOrden(
    pagarInmediatamente: boolean,
    opciones?: { idMetodoPago?: number; referencia?: string | null; paypalTxId?: string }
  ): void {
    const user = this.auth.currentUser();
    if (!user || this.cart.items().length === 0) return;

    this.saving.set(true);
    this.errorMsg.set('');
    this.infoMsg.set('');
    this.pagoMensaje.set('');
    this.ordenConfirmada.set(null);

    const idMetodo = opciones?.idMetodoPago ?? this.idMetodoPago;

    this.api.crearOrden({
      idCliente: user.idPersona,
      idMoneda: this.idMoneda,
      idMetodoPago: idMetodo,
      direccionEnvio: this.direccionEnvio || null,
      referencia: opciones?.referencia ?? null,
      pagarInmediatamente,
      detalles: this.cart.items().map((i) => ({ idObra: i.idObra, cantidad: 1 }))
    }).subscribe({
      next: (res) => {
        this.saving.set(false);
        this.ordenConfirmada.set(res);
        if (opciones?.paypalTxId) {
          this.pagoMensaje.set(
            `Pago PayPal aprobado (Ref: ${opciones.paypalTxId}). Orden #${res.idOrden} registrada como ${res.estadoOrden}.`
          );
        }
        this.cart.clear();
        this.cargarHistorial();
      },
      error: (err) => {
        this.saving.set(false);
        const baseMsg = err.error?.message || 'No se pudo procesar la orden.';
        if (opciones?.paypalTxId) {
          this.errorMsg.set(
            `El pago en PayPal (${opciones.paypalTxId}) fue aprobado, pero no se pudo registrar en el museo: ${baseMsg}`
          );
        } else {
          this.errorMsg.set(baseMsg);
        }
      }
    });
  }

  pagarSaldo(orden: HistorialOrdenResponse): void {
    this.saving.set(true);
    this.errorMsg.set('');
    this.infoMsg.set('');
    this.pagoMensaje.set('');

    this.api.registrarPago(orden.idOrden, {
      idMetodoPago: this.idMetodoPago,
      monto: orden.saldoPendiente
    }).subscribe({
      next: (res) => {
        this.saving.set(false);
        this.pagoMensaje.set(`Orden #${res.idOrden}: ${res.mensaje}`);
        this.cargarHistorial();
      },
      error: (err) => {
        this.saving.set(false);
        this.errorMsg.set(err.error?.message || 'No se pudo registrar el pago.');
      }
    });
  }

  private getPaypalMetodoPagoId(): number {
    const paypalMetodo = this.metodosPago().find((m) =>
      m.nombre.toLowerCase().includes('paypal')
    );
    return paypalMetodo?.idMetodoPago ?? this.idMetodoPago;
  }

  private clearRetryTimer(kind: 'cart' | 'pending'): void {
    if (kind === 'cart' && this.paypalRetryTimer) {
      clearTimeout(this.paypalRetryTimer);
      this.paypalRetryTimer = undefined;
      this.paypalRetries = 0;
    }
    if (kind === 'pending' && this.paypalPendingRetryTimer) {
      clearTimeout(this.paypalPendingRetryTimer);
      this.paypalPendingRetryTimer = undefined;
      this.paypalPendingRetries = 0;
    }
  }

  private scheduleRenderCartPaypal(): void {
    this.clearRetryTimer('cart');
    this.tryRenderCartPaypal();
  }

  private tryRenderCartPaypal(): void {
    if (this.paypalRendered || !this.paypalEl) return;

    const paypal = (window as any).paypal;
    if (!paypal?.Buttons) {
      if (this.paypalRetries < 25) {
        this.paypalRetries++;
        this.paypalRetryTimer = setTimeout(() => this.tryRenderCartPaypal(), 200);
      }
      return;
    }

    this.paypalRendered = true;
    this.paypalEl.innerHTML = '';

    paypal.Buttons({
      createOrder: async (_data: unknown, actions: any) => {
        const items = this.cart.items();
        if (!this.auth.isAuthenticated() || items.length === 0) {
          this.zone.run(() => {
            this.errorMsg.set('Debes iniciar sesión y tener obras en el carrito para pagar con PayPal.');
          });
          throw new Error('Carrito vacío o sesión no iniciada');
        }

        try {
          const obras = await firstValueFrom(
            forkJoin(items.map((item) => this.api.getObraById(item.idObra)))
          );

          for (const obra of obras) {
            if (!obra.activa || !obra.enVenta || obra.precio == null) {
              throw new Error(`La obra "${obra.titulo}" ya no está disponible para la venta.`);
            }
          }

          const totalUsd = obras.reduce((sum, obra) => {
            const precio = obra.precio ?? 0;
            const impuesto = Math.round(precio * 0.15 * 100) / 100;
            const totalItem = precio + impuesto;
            return sum + (obra.moneda === 'USD' ? totalItem : totalItem / TASA_CAMBIO_HNL_USD);
          }, 0);
          const montoUsd = Math.max(0.01, Math.round(totalUsd * 100) / 100).toFixed(2);

          this.zone.run(() => {
            this.errorMsg.set('');
            this.infoMsg.set('');
          });

          return actions.order.create({
            purchase_units: [
              {
                description: 'Orden Lucem Museum',
                amount: {
                  currency_code: 'USD',
                  value: montoUsd
                }
              }
            ]
          });
        } catch (err: any) {
          const msg = err?.error?.message || err?.message || 'No se pudo validar las obras del carrito.';
          this.zone.run(() => {
            this.errorMsg.set(msg);
          });
          throw err;
        }
      },
      onApprove: (_data: unknown, actions: any) => {
        return actions.order.capture().then((details: any) => {
          const txId = String(
            details?.purchase_units?.[0]?.payments?.captures?.[0]?.id ||
            details?.id ||
            'PAYPAL'
          ).slice(0, 60);

          this.zone.run(() => {
            const idMetodoPaypal = this.getPaypalMetodoPagoId();
            this.idMetodoPago = idMetodoPaypal;
            this.infoMsg.set(`Pago PayPal aprobado (${txId}). Registrando orden en el museo...`);
            this.procesarOrden(true, {
              idMetodoPago: idMetodoPaypal,
              referencia: txId,
              paypalTxId: txId
            });
          });
        });
      },
      onCancel: () => {
        this.zone.run(() => {
          this.infoMsg.set('Pago con PayPal cancelado. Tu carrito permanece guardado.');
        });
      },
      onError: (err: unknown) => {
        console.error('Error PayPal:', err);
        this.zone.run(() => {
          if (!this.errorMsg()) {
            this.errorMsg.set('Ocurrió un error al procesar el pago con PayPal.');
          }
        });
      }
    }).render(this.paypalEl);
  }

  private scheduleRenderPendingPaypal(): void {
    this.clearRetryTimer('pending');
    this.tryRenderPendingPaypal();
  }

  private tryRenderPendingPaypal(): void {
    const orden = this.ordenParaPaypal();
    if (!orden || !this.paypalPendingEl || this.paypalPendingRenderedForId === orden.idOrden) {
      return;
    }

    const paypal = (window as any).paypal;
    if (!paypal?.Buttons) {
      if (this.paypalPendingRetries < 25) {
        this.paypalPendingRetries++;
        this.paypalPendingRetryTimer = setTimeout(() => this.tryRenderPendingPaypal(), 200);
      }
      return;
    }

    this.paypalPendingRenderedForId = orden.idOrden;
    this.paypalPendingEl.innerHTML = '';
    const montoUsd = this.calcularUsdOrden(orden).toFixed(2);

    paypal.Buttons({
      createOrder: (_data: unknown, actions: any) => {
        return actions.order.create({
          purchase_units: [
            {
              description: `Lucem Museum — Orden #${orden.idOrden}`,
              amount: {
                currency_code: 'USD',
                value: montoUsd
              }
            }
          ]
        });
      },
      onApprove: (_data: unknown, actions: any) => {
        return actions.order.capture().then((details: any) => {
          const txId = String(
            details?.purchase_units?.[0]?.payments?.captures?.[0]?.id ||
            details?.id ||
            'PAYPAL'
          ).slice(0, 60);

          this.zone.run(() => {
            const idMetodoPaypal = this.getPaypalMetodoPagoId();
            this.saving.set(true);
            this.errorMsg.set('');
            this.infoMsg.set('');
            this.api.registrarPago(orden.idOrden, {
              idMetodoPago: idMetodoPaypal,
              monto: orden.saldoPendiente,
              referencia: txId
            }).subscribe({
              next: (res) => {
                this.saving.set(false);
                this.pagoMensaje.set(
                  `Orden #${res.idOrden}: ${res.mensaje} (PayPal Ref: ${txId})`
                );
                this.cerrarPaypalSaldo();
                this.cargarHistorial();
              },
              error: (err) => {
                this.saving.set(false);
                const msg = err.error?.message || 'No se pudo registrar el pago.';
                this.errorMsg.set(
                  `Pago PayPal (${txId}) aprobado, pero falló el registro en la orden #${orden.idOrden}: ${msg}`
                );
              }
            });
          });
        });
      },
      onCancel: () => {
        this.zone.run(() => {
          this.infoMsg.set(`Pago PayPal de la orden #${orden.idOrden} cancelado.`);
        });
      },
      onError: (err: unknown) => {
        console.error('Error PayPal saldo pendiente:', err);
        this.zone.run(() => {
          this.errorMsg.set('Ocurrió un error al procesar el pago pendiente con PayPal.');
        });
      }
    }).render(this.paypalPendingEl);
  }
}
