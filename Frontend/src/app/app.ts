import { Component, inject } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { AuthService } from './core/services/auth.service';
import { CartService } from './core/services/cart.service';
import { ThemeService } from './core/services/theme.service';
import { AmbientAudioService } from './core/services/ambient-audio.service';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet, RouterLink, RouterLinkActive],
  templateUrl: './app.html',
  styleUrl: './app.css'
})
export class App {
  readonly auth = inject(AuthService);
  readonly cart = inject(CartService);
  readonly theme = inject(ThemeService);
  readonly ambientAudio = inject(AmbientAudioService);
  onVolumeInput(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.ambientAudio.setVolume(Number(input.value));
    }
}
