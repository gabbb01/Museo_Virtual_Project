import { Injectable, computed, signal } from '@angular/core';
import { CartItem } from '../models/api.models';

const CART_KEY = 'lucem_cart_items';

@Injectable({ providedIn: 'root' })
export class CartService {
  private readonly _items = signal<CartItem[]>(this.loadCart());

  readonly items = this._items.asReadonly();
  readonly count = computed(() => this._items().reduce((acc, i) => acc + i.cantidad, 0));
  readonly subtotal = computed(() =>
    this._items().reduce((acc, i) => acc + i.precio * i.cantidad, 0)
  );
  readonly impuesto = computed(() => Math.round(this.subtotal() * 0.15 * 100) / 100);
  readonly total = computed(() => this.subtotal() + this.impuesto());

  addItem(item: Omit<CartItem, 'cantidad'>): void {
    const current = [...this._items()];
    const existing = current.find((x) => x.idObra === item.idObra);
    if (!existing) {
      current.push({ ...item, cantidad: 1 });
      this.persist(current);
    }
  }

  removeItem(idObra: number): void {
    const updated = this._items().filter((x) => x.idObra !== idObra);
    this.persist(updated);
  }

  updateQuantity(idObra: number, cantidad: number): void {
    if (cantidad <= 0) {
      this.removeItem(idObra);
      return;
    }
    const updated = this._items().map((x) =>
      x.idObra === idObra ? { ...x, cantidad } : x
    );
    this.persist(updated);
  }

  clear(): void {
    this.persist([]);
  }

  private persist(items: CartItem[]): void {
    this._items.set(items);
    localStorage.setItem(CART_KEY, JSON.stringify(items));
  }

  private loadCart(): CartItem[] {
    try {
      const raw = localStorage.getItem(CART_KEY);
      const parsed = raw ? (JSON.parse(raw) as CartItem[]) : [];
      return parsed.map((item) => ({ ...item, cantidad: 1 }));
    } catch {
      return [];
    }
  }
}
