import { Injectable, signal } from '@angular/core';

@Injectable({
  providedIn: 'root',
})
export class AmbientAudioService {
  private audio: HTMLAudioElement;
  /** true si el ambiente se pausó porque empezó una audioguía (y debe continuar al terminar). */
  private pausedByGuide = false;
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
    // Si la persona usa el botón, ella toma el control: ya no se reanuda solo al terminar la audioguía.
    this.pausedByGuide = false;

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

  /** Pausa el ambiente mientras suena una audioguía (solo si estaba sonando). */
  suspendForGuide(): void {
    if (!this.audio.paused) {
      this.pausedByGuide = true;
      this.audio.pause();
    }
  }

  /** Continúa el ambiente al terminar la audioguía (solo si lo pausó la audioguía). */
  async resumeAfterGuide(): Promise<void> {
    if (!this.pausedByGuide) return;
    this.pausedByGuide = false;
    if (this.audio.paused) {
      try {
        await this.audio.play();
      } catch {
        this.isPlaying.set(false);
      }
    }
  }

  setVolume(value: number): void {
    const clamped = Math.max(0, Math.min(1, value));
    this.volume.set(clamped);
    this.audio.volume = clamped;
  }
}