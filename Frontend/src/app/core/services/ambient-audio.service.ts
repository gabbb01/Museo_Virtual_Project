import { Injectable, signal } from '@angular/core';

@Injectable({
  providedIn: 'root',
})
export class AmbientAudioService {
  private audio: HTMLAudioElement;
  readonly isPlaying = signal(false);
  readonly volume = signal(0.35); // Volumen ambiental suave (35%)

  constructor() {
    this.audio = new Audio('/AudioCocoteo.mp3');
    this.audio.loop = true;
    this.audio.volume = this.volume();

    this.audio.addEventListener('play', () => this.isPlaying.set(true));
    this.audio.addEventListener('pause', () => this.isPlaying.set(false));
  }

  async toggle(): Promise<void> {
    if (this.audio.paused) {
      try {
        await this.audio.play();
      } catch {
        // Si el navegador bloquea reproducción automática, reintentará en interacción del usuario
        this.isPlaying.set(false);
      }
    } else {
      this.audio.pause();
    }
  }

  setVolume(value: number): void {
    const clamped = Math.max(0, Math.min(1, value));
    this.volume.set(clamped);
    this.audio.volume = clamped;
  }
}