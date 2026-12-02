import { Routes } from '@angular/router';
import { roleGuard } from './core/guards/auth.guard';
import { InicioComponent } from './pages/inicio/inicio.component';
import { AccesoComponent } from './pages/acceso/acceso.component';
import { CatalogoComponent } from './pages/catalogo/catalogo.component';
import { DetalleObraComponent } from './pages/detalle-obra/detalle-obra.component';
import { ExposicionesComponent } from './pages/exposiciones/exposiciones.component';
import { EventosComponent } from './pages/eventos/eventos.component';
import { CarritoComponent } from './pages/carrito/carrito.component';
import { AdminObrasComponent } from './pages/admin-obras/admin-obras.component';
import { AdminClientesComponent } from './pages/admin-clientes/admin-clientes.component';
import { CuradorExposicionesComponent } from './pages/curador-exposiciones/curador-exposiciones.component';

export const routes: Routes = [
  { path: '', redirectTo: 'inicio', pathMatch: 'full' },
  { path: 'inicio', component: InicioComponent },
  { path: 'acceso', component: AccesoComponent },
  { path: 'catalogo', component: CatalogoComponent },
  { path: 'obras/:id', component: DetalleObraComponent },
  { path: 'exposiciones', component: ExposicionesComponent },
  { path: 'eventos', component: EventosComponent },
  { path: 'carrito', component: CarritoComponent },
  {
    path: 'admin/obras',
    component: AdminObrasComponent,
    canActivate: [roleGuard(['Administrador', 'Curador Jefe', 'Curador Asociado'])]
  },
  {
    path: 'admin/clientes',
    component: AdminClientesComponent,
    canActivate: [roleGuard(['Administrador', 'Gestor de Tienda'])]
  },
  {
    path: 'curador/exposiciones',
    component: CuradorExposicionesComponent,
    canActivate: [roleGuard(['Administrador', 'Curador Jefe', 'Curador Asociado'])]
  },
  { path: '**', redirectTo: 'inicio' }
];
