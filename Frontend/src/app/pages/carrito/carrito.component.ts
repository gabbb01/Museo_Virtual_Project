import { Component, ElementRef, OnInit, AfterViewInit, ViewChild, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe, DecimalPipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { CartService } from '../../core/services/cart.service';
import { AuthService } from '../../core/services/auth.service';
import { MuseoApiService } from '../../core/services/api.service';
import {
  HistorialOrdenResponse,
  MetodoPago,
  Moneda,
  OrdenCompraResponse
} from '../../core/models/api.models';

@Component({
  selector: 'app-carrito',
  standalone: true,
  imports: [FormsModule, DatePipe, DecimalPipe, RouterLink],
  templateUrl: './carrito.component.html',
  styleUrl: './carrito.component.css'
})
export class CarritoComponent implements OnInit, AfterViewInit {
  readonly cart = inject(CartService);
  readonly auth = inject(AuthService);
  private readonly api = inject(MuseoApiService);

  readonly metodosPago = signal<MetodoPago[]>([]);
  readonly monedas = signal<Moneda[]>([]);
  readonly historial = signal<HistorialOrdenResponse[]>([]);
  readonly ordenConfirmada = signal<OrdenCompraResponse | null>(null);
  readonly pagoMensaje = signal('');
  readonly saving = signal(false);
  readonly errorMsg = signal('');

  idMetodoPago = 1;
  idMoneda = 1;
  direccionEnvio = '';

  @ViewChild('paypalBtnContainer') paypalBtnContainer?: ElementRef<HTMLDivElement>;
  private paypalRendered = false;

  ngAfterViewInit(): void {
    this.renderPaypalButtons();
  }

  private renderPaypalButtons(): void {
    const paypal = (window as any).paypal;
    const container = this.paypalBtnContainer?.nativeElement;
    if (!paypal || !container || this.paypalRendered) return;

    this.paypalRendered = true;

    paypal.Buttons({
      createOrder: (_data: unknown, actions: any) => {
        // Conversión de referencia HNL -> USD para pruebas en Sandbox
        const totalHnl = this.cart.total();
        const montoUsd = Math.max(1, Math.round((totalHnl / 25) * 100) / 100).toFixed(2);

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
      },
      onApprove: (_data: unknown, actions: any) => {
        return actions.order.capture().then((details: any) => {
          // Pago aprobado en PayPal Sandbox -> registramos la orden pagada en tu API .NET
          this.pagoMensaje.set(
            `Pago PayPal aprobado (${details.id}). Registrando orden en el museo...`
          );
          this.procesarOrden(true);
        });
      },
      onError: (err: unknown) => {
        console.error('Error PayPal:', err);
        this.errorMsg.set('Ocurrió un error al procesar el pago con PayPal.');
      }
    }).render(container);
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
        const hnl = mon.find((x) => x.codigo === 'HNL');
        if (hnl) this.idMoneda = hnl.idMoneda;
      }
    });
    if (this.auth.isAuthenticated()) {
      this.cargarHistorial();
    }
  }

  cargarHistorial(): void {
    this.api.getMisOrdenes().subscribe({
      next: (h) => this.historial.set(h)
    });
  }

  procesarOrden(pagarInmediatamente: boolean): void {
    const user = this.auth.currentUser();
    if (!user || this.cart.items().length === 0) return;

    this.saving.set(true);
    this.errorMsg.set('');
    this.pagoMensaje.set('');
    this.ordenConfirmada.set(null);

    this.api.crearOrden({
      idCliente: user.idPersona,
      idMoneda: this.idMoneda,
      idMetodoPago: this.idMetodoPago,
      direccionEnvio: this.direccionEnvio || null,
      pagarInmediatamente,
      detalles: this.cart.items().map((i) => ({ idObra: i.idObra, cantidad: 1 }))
    }).subscribe({
      next: (res) => {
        this.saving.set(false);
        this.ordenConfirmada.set(res);
        this.cart.clear();
        this.cargarHistorial();
      },
      error: (err) => {
        this.saving.set(false);
        this.errorMsg.set(err.error?.message || 'No se pudo procesar la orden.');
      }
    });
  }

  pagarSaldo(orden: HistorialOrdenResponse): void {
    this.saving.set(true);
    this.errorMsg.set('');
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
}
