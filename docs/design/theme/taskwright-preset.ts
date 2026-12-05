// src/frontend/taskwright-web/src/app/core/theme/taskwright-preset.ts
import { definePreset } from '@primeuix/themes';
import Aura from '@primeuix/themes/aura';

export const TaskwrightPreset = definePreset(Aura, {
  semantic: {
    primary: {
      50: '#EEF4FF',
      100: '#D9E6FF',
      200: '#A6C8FF',
      300: '#7FB0FF',
      400: '#4F8CFF',
      500: '#3B76F0',
      600: '#2D5FD0',
      700: '#2449A8',
      800: '#1E3A80',
      900: '#1E2A4A',
      950: '#121B33',
    },
    colorScheme: {
      light: {
        primary: {
          color: '{primary.600}',
          contrastColor: '#ffffff',
          hoverColor: '{primary.700}',
          activeColor: '{primary.800}',
        },
        highlight: {
          background: '{primary.50}',
          focusBackground: '{primary.100}',
          color: '{primary.700}',
          focusColor: '{primary.800}',
        },
      },
      dark: {
        surface: {
          0: '#FFFFFF',
          50: '#E8EAF2',
          100: '#C9CEDF',
          200: '#9AA1B8',
          300: '#7C839B',
          400: '#646B82',
          500: '#4A5066',
          600: '#272C3D',
          700: '#1A1E2B',
          800: '#12151F',
          900: '#0B0D14',
          950: '#07080D',
        },
        primary: {
          color: '{primary.400}',
          contrastColor: '#0B0D14',
          hoverColor: '{primary.300}',
          activeColor: '{primary.200}',
        },
        highlight: {
          background: 'rgba(79, 140, 255, 0.16)',
          focusBackground: 'rgba(79, 140, 255, 0.24)',
          color: '#7FB0FF',
          focusColor: '#A6C8FF',
        },
        mask: { background: 'rgba(7, 8, 13, 0.7)', color: '#9AA1B8' },
        formField: {
          background: '#0B0D14',
          disabledBackground: '#1A1E2B',
          filledBackground: '#12151F',
          filledHoverBackground: '#1A1E2B',
          filledFocusBackground: '#12151F',
          borderColor: '#272C3D',
          hoverBorderColor: '#4A5066',
          focusBorderColor: '{primary.color}',
          color: '#E8EAF2',
          disabledColor: '#646B82',
          placeholderColor: '#646B82',
          iconColor: '#9AA1B8',
        },
        text: {
          color: '#E8EAF2',
          hoverColor: '#FFFFFF',
          mutedColor: '#9AA1B8',
          hoverMutedColor: '#E8EAF2',
        },
        content: {
          background: '#12151F',
          hoverBackground: '#1A1E2B',
          borderColor: '#272C3D',
          color: '{text.color}',
          hoverColor: '{text.hover.color}',
        },
        overlay: {
          select: { background: '#1A1E2B', borderColor: '#272C3D', color: '{text.color}' },
          popover: { background: '#1A1E2B', borderColor: '#272C3D', color: '{text.color}' },
          modal: { background: '#12151F', borderColor: '#272C3D', color: '{text.color}' },
        },
        navigation: {
          item: {
            focusBackground: '#1A1E2B',
            activeBackground: '#1A1E2B',
            color: '{text.color}',
            focusColor: '{text.hover.color}',
            activeColor: '{text.hover.color}',
            icon: { color: '#9AA1B8', focusColor: '#E8EAF2', activeColor: '#E8EAF2' },
          },
        },
      },
    },
  },
});
