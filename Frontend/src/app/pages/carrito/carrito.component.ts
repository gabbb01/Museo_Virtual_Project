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
  template: `
    <div class="page-container">
      <div class="page-header">
        <div>
          <h1 class="page-title">Carrito y pago</h1>
          <p class="page-subtitle">Revisa tu orden de compra y elige cómo pagar.</p>
        </div>
      </div>

      <div class="grid-2" style="align-items: start;">
        <div class="card">
          @if (cart.items().length === 0) {
            <p style="color: var(--text-secondary); margin: 0 0 14px;">Tu carrito está vacío.</p>
            <a routerLink="/catalogo" class="btn btn-outline">Explorar catálogo</a>
          } @else {
            <div class="table-wrap">
              <table class="museum-table">
                <thead>
                  <tr>
                    <th>Obra</th>
                    <th>Cant.</th>
                    <th>Precio</th>
                    <th></th>
                  </tr>
                </thead>
                <tbody>
                  @for (item of cart.items(); track item.idObra) {
                    <tr>
                      <td>
                        <strong>{{ item.titulo }}</strong>
                        @if (item.artista) {
                          <div style="font-size: 12px; color: var(--text-secondary);">{{ item.artista }}</div>
                        }
                      </td>
                      <td>1</td>
                      <td>{{ item.moneda === 'USD' ? '$' : 'L' }} {{ item.precio | number:'1.0-2' }}</td>
                      <td>
                        <button type="button" class="btn btn-danger btn-sm" (click)="cart.removeItem(item.idObra)">Quitar</button>
                      </td>
                    </tr>
                  }
                </tbody>
              </table>
            </div>
          }
        </div>

        <div class="card">
          <div class="summary-rows">
            <div class="summary-row">
              <span>Subtotal</span>
              <strong>L {{ cart.subtotal() | number:'1.0-2' }}</strong>
            </div>
            <div class="summary-row">
              <span>Impuesto (15%)</span>
              <strong>L {{ cart.impuesto() | number:'1.0-2' }}</strong>
            </div>
            <div class="summary-row total-row">
              <span>Total</span>
              <strong>L {{ cart.total() | number:'1.0-2' }}</strong>
            </div>
          </div>

          @if (errorMsg()) {
            <div class="alert alert-error">{{ errorMsg() }}</div>
          }

          @if (pagoMensaje()) {
            <div class="alert alert-success">{{ pagoMensaje() }}</div>
          }

          @if (ordenConfirmada(); as oc) {
            <div class="alert alert-success">
              @if (oc.ordenesCreadas && oc.ordenesCreadas.length > 1) {
                <div>Se registraron {{ oc.ordenesCreadas.length }} órdenes de compra:</div>
                @for (ord of oc.ordenesCreadas; track ord.idOrden) {
                  <div>
                    Orden <strong>#{{ ord.idOrden }}</strong> ({{ ord.estadoOrden }}) por
                    <strong>{{ ord.moneda }} {{ ord.total | number:'1.2-2' }}</strong>.
                  </div>
                }
              } @else {
                Orden <strong>#{{ oc.idOrden }}</strong> registrada ({{ oc.estadoOrden }}) por
                <strong>{{ oc.moneda }} {{ oc.total | number:'1.2-2' }}</strong>.
              }
            </div>
          }

          @if (!auth.isAuthenticated()) {
            <div class="alert alert-info">
              Debes <a routerLink="/acceso" style="text-decoration: underline;">iniciar sesión</a> para confirmar y pagar tu orden.
            </div>
          }

          <form (ngSubmit)="procesarOrden(true)" class="pay-form">
            <div class="form-group">
              <label class="form-label">Método de pago</label>
              <select class="form-control" [(ngModel)]="idMetodoPago" name="idMetodoPago" required>
                @for (m of metodosPago(); track m.idMetodoPago) {
                  <option [ngValue]="m.idMetodoPago">{{ m.nombre }}</option>
                }
              </select>
            </div>

            <div class="form-group">
              <label class="form-label">Moneda</label>
              <select class="form-control" [(ngModel)]="idMoneda" name="idMoneda" required>
                @for (mon of monedas(); track mon.idMoneda) {
                  <option [ngValue]="mon.idMoneda">{{ mon.codigo }} — {{ mon.nombre }}</option>
                }
              </select>
            </div>

            <div class="form-group">
              <label class="form-label">Dirección de envío</label>
              <input
                type="text"
                class="form-control"
                [(ngModel)]="direccionEnvio"
                name="direccionEnvio"
                placeholder="Colonia, calle, ciudad..."
              />
            </div>

            <div class="grid-2" style="gap: 10px;">
              <button
                type="submit"
                class="btn btn-primary"
                [disabled]="saving() || cart.items().length === 0 || !auth.isAuthenticated()"
              >
                {{ saving() ? 'Procesando...' : 'Confirmar y pagar' }}
              </button>
              <button
                type="button"
                class="btn btn-outline"
                [disabled]="saving() || cart.items().length === 0 || !auth.isAuthenticated()"
                (click)="procesarOrden(false)"
              >
                Crear orden pendiente
              </button>
            </div>
          </form>
        </div>
      </div>

      @if (auth.isAuthenticated()) {
        <div class="card" style="margin-top: 24px;">
          <h2 class="card-title">Historial de órdenes</h2>
          @if (historial().length === 0) {
            <p style="color: var(--text-secondary); margin: 0;">Aún no tienes órdenes registradas.</p>
          } @else {
            <div class="table-wrap">
              <table class="museum-table">
                <thead>
                  <tr>
                    <th># Orden</th>
                    <th>Fecha</th>
                    <th>Estado</th>
                    <th>Total</th>
                    <th>Saldo pendiente</th>
                    <th></th>
                  </tr>
                </thead>
                <tbody>
                  @for (h of historial(); track h.idOrden) {
                    <tr>
                      <td>#{{ h.idOrden }}</td>
                      <td>{{ h.fechaOrden | date:'dd/MM/yyyy HH:mm' }}</td>
                      <td>
                        <span class="pill-badge" [class.success]="h.estadoOrden === 'Pagada'">
                          {{ h.estadoOrden }}
                        </span>
                      </td>
                      <td><strong>{{ h.moneda }} {{ h.total | number:'1.2-2' }}</strong></td>
                      <td>{{ h.moneda }} {{ h.saldoPendiente | number:'1.2-2' }}</td>
                      <td>
                        @if (h.estadoOrden === 'Pendiente de Pago' && h.saldoPendiente > 0) {
                          <button
                            type="button"
                            class="btn btn-primary btn-sm"
                            [disabled]="saving()"
                            (click)="pagarSaldo(h)"
                          >
                            Pagar saldo
                          </button>
                        }
                      </td>
                    </tr>
                  }
                </tbody>
              </table>
            </div>
          }
        </div>
      }
    </div>
  `,
  styles: [`
    .summary-rows {
      display: flex;
      flex-direction: column;
      gap: 10px;
      margin-bottom: 18px;
    }
    .summary-row {
      display: flex;
      justify-content: space-between;
      align-items: center;
      font-size: 14px;
    }
    .total-row {
      padding-top: 10px;
      border-top: 1px solid var(--border-color);
      font-size: 17px;
    }
    .total-row strong {
      color: var(--accent);
    }
    .pay-form {
      display: flex;
      flex-direction: column;
      gap: 14px;
      <div
      #paypalBtnContainer
      [style.display]="(cart.items().length > 0 && auth.isAuthenticated()) ? 'block' : 'none'"
      style="margin-top: 12px;"
      ></div>
    }
  `]
})
export class CarritoComponent implements OnInit {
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
