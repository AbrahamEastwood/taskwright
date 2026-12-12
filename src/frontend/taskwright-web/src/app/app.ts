import { Component, signal } from '@angular/core';
import { RouterOutlet } from '@angular/router';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet],
  templateUrl: './app.html',
  styleUrl: './app.css',
})
export class App {
  protected readonly title = signal('Taskwright');
  protected readonly showHighlights = signal(true);
  protected readonly highlights = signal<readonly string[]>([
    'Standalone components & signals',
    'Angular strict templates & TypeScript strict mode',
    'ESLint (angular-eslint) & Prettier',
  ]);

  protected toggleHighlights(): void {
    this.showHighlights.update((visible) => !visible);
  }
}
