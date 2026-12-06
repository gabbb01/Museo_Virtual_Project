import { Injectable, computed, effect, inject, signal, untracked } from '@angular/core';
import { CartItem } from '../models/api.models';
import { AuthService } from './auth.service';

/** Todos los carritos guardados en el navegador, uno por cuenta (más uno para visitantes sin sesión). */
const CARTS_KEY = 'lucem_carts';
/** Clave del carrito antiguo (compartido entre cuentas). Se elimina. */
const LEGACY_CART_KEY = 'lucem_cart_items';
const GUEST = 'guest';

type CartsMap = Record<string, CartItem[]>;

@Injectable({ providedIn: 'root' })
export class CartService {
  private readonly auth = inject(AuthService);
  private readonly _carts = signal<CartsMap>(this.loadCarts());

  /** Dueño del carrito: la cuenta con sesión iniciada, o 'guest' si no hay sesión. */
  private readonly owner = computed(() => {
    const user = this.auth.currentUser();
    return this.auth.isAuthenticated() && user ? `user-${user.idPersona}` : GUEST;
  });

  readonly items = computed<CartItem[]>(() => this._carts()[this.owner()] ?? []);
  readonly count = computed(() => this.items().reduce((acc, i) => acc + i.cantidad, 0));
  readonly subtotal = computed(() =>
    this.items().reduce((acc, i) => acc + i.precio * i.cantidad, 0)
  );
  readonly impuesto = computed(() => Math.round(this.subtotal() * 0.15 * 100) / 100);
  readonly total = computed(() => this.subtotal() + this.impuesto());

  constructor() {
    // Al iniciar sesión, lo que un visitante agregó sin cuenta pasa al carrito de esa cuenta.
    let anterior = this.owner();
    effect(() => {
      const actual = this.owner();
      untracked(() => {
        if (anterior === GUEST && actual !== GUEST) {
          this.moverCarritoDeVisitanteA(actual);
        }
        anterior = actual;
      });
    });
  }

  addItem(item: Omit<CartItem, 'cantidad'>): void {
    const current = [...this.items()];
    const existing = current.find((x) => x.idObra === item.idObra);
    if (!existing) {
      current.push({ ...item, cantidad: 1 });
      this.persist(current);
    }
  }

  removeItem(idObra: number): void {
    const updated = this.items().filter((x) => x.idObra !== idObra);
    this.persist(updated);
  }

  updateQuantity(idObra: number, cantidad: number): void {
    if (cantidad <= 0) {
      this.removeItem(idObra);
      return;
    }
    const updated = this.items().map((x) =>
      x.idObra === idObra ? { ...x, cantidad } : x
    );
    this.persist(updated);
  }

  clear(): void {
    this.persist([]);
  }

  private persist(items: CartItem[]): void {
    this.save({ ...this._carts(), [this.owner()]: items });
  }

  private save(carts: CartsMap): void {
    this._carts.set(carts);
    try {
      localStorage.setItem(CARTS_KEY, JSON.stringify(carts));
    } catch {
      // Si el navegador no deja guardar, el carrito sigue funcionando en memoria.
    }
  }

  private moverCarritoDeVisitanteA(owner: string): void {
    const carts = { ...this._carts() };
    const visitante = carts[GUEST] ?? [];
    if (visitante.length === 0) return;

    const propio = [...(carts[owner] ?? [])];
    for (const item of visitante) {
      if (!propio.some((x) => x.idObra === item.idObra)) {
        propio.push(item);
      }
    }
    carts[owner] = propio;
    delete carts[GUEST];
    this.save(carts);
  }

  private loadCarts(): CartsMap {
    try {
      // El carrito antiguo era compartido entre cuentas: se descarta.
      localStorage.removeItem(LEGACY_CART_KEY);

      const raw = localStorage.getItem(CARTS_KEY);
      const parsed = raw ? (JSON.parse(raw) as CartsMap) : {};
      const limpio: CartsMap = {};
      for (const [owner, items] of Object.entries(parsed)) {
        if (Array.isArray(items)) {
          limpio[owner] = items.map((item) => ({ ...item, cantidad: 1 }));
        }
      }
      return limpio;
    } catch {
      return {};
    }
  }
}
