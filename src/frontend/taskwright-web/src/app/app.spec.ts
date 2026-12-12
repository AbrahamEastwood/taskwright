import { TestBed } from '@angular/core/testing';
import { App } from './app';

describe('App', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [App],
    }).compileComponents();
  });

  it('should create the app', () => {
    const fixture = TestBed.createComponent(App);
    const app = fixture.componentInstance;
    expect(app).toBeTruthy();
  });

  it('should render title and initial workspace highlights', async () => {
    const fixture = TestBed.createComponent(App);
    await fixture.whenStable();
    const compiled = fixture.nativeElement as HTMLElement;

    expect(compiled.querySelector('h1')?.textContent).toContain('Taskwright');

    const items = compiled.querySelectorAll('#workspace-highlights li');
    expect(items.length).toBe(3);
  });

  it('should toggle workspace highlights via signal state', async () => {
    const fixture = TestBed.createComponent(App);
    await fixture.whenStable();
    const compiled = fixture.nativeElement as HTMLElement;
    const button = compiled.querySelector('button.toggle-btn') as HTMLButtonElement;

    expect(button.getAttribute('aria-expanded')).toBe('true');
    expect(compiled.querySelector('#workspace-highlights')).not.toBeNull();

    button.click();
    await fixture.whenStable();

    expect(button.getAttribute('aria-expanded')).toBe('false');
    expect(compiled.querySelector('#workspace-highlights')).toBeNull();

    button.click();
    await fixture.whenStable();

    expect(button.getAttribute('aria-expanded')).toBe('true');
    expect(compiled.querySelector('#workspace-highlights')).not.toBeNull();
  });
});
