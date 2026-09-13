import { colors } from './colors';
import { spacing } from './spacing';
import { typography } from './typography';

export const theme = {
    colors: colors.dark, // Defaulting to dark for now as per user preference
    spacing,
    typography,
    shadows: {
        small: {
            shadowColor: "#000",
            shadowOffset: { width: 0, height: 2 },
            shadowOpacity: 0.25,
            shadowRadius: 3.84,
            elevation: 2,
        },
        medium: {
            shadowColor: "#000",
            shadowOffset: { width: 0, height: 4 },
            shadowOpacity: 0.30,
            shadowRadius: 4.65,
            elevation: 4,
        },
        glow: {
            shadowColor: colors.dark.primary,
            shadowOffset: { width: 0, height: 0 },
            shadowOpacity: 0.5,
            shadowRadius: 10,
            elevation: 10,
        }
    }
};

export { colors, spacing, typography };
