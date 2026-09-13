import React, { useState } from 'react';
import { TextInput, View, Text, StyleSheet, TouchableOpacity, Animated } from 'react-native';
import { colors } from '../theme/colors';
import { spacing, typography } from '../theme';

const Input = ({
    label,
    value,
    onChangeText,
    placeholder,
    secureTextEntry,
    style,
    editable = true,
    theme,
    leftIcon,
    rightIcon,
    onRightIconPress
}) => {
    const activeTheme = theme || colors.dark; // Default to dark for consistency
    const [isFocused, setIsFocused] = useState(false);

    return (
        <View style={[styles.container, style]}>
            {label && <Text style={[styles.label, { color: activeTheme.textSecondary }]}>{label}</Text>}
            <View style={[
                styles.inputContainer,
                {
                    backgroundColor: activeTheme.inputBackground,
                    borderColor: isFocused ? activeTheme.primary : activeTheme.border,
                    borderWidth: isFocused ? 1.5 : 1,
                    shadowColor: activeTheme.primary,
                    shadowOffset: { width: 0, height: 0 },
                    shadowOpacity: isFocused ? 0.2 : 0,
                    shadowRadius: 8,
                    elevation: isFocused ? 4 : 0,
                }
            ]}>
                {leftIcon && (
                    <View style={styles.leftIcon}>
                        {leftIcon}
                    </View>
                )}
                <TextInput
                    style={[styles.input, { color: activeTheme.text }]}
                    value={value}
                    onChangeText={onChangeText}
                    placeholder={placeholder}
                    secureTextEntry={secureTextEntry}
                    placeholderTextColor={activeTheme.textSecondary}
                    editable={editable}
                    onFocus={() => setIsFocused(true)}
                    onBlur={() => setIsFocused(false)}
                />
                {rightIcon && (
                    <TouchableOpacity onPress={onRightIconPress} style={styles.rightIcon}>
                        {rightIcon}
                    </TouchableOpacity>
                )}
            </View>
        </View>
    );
};

const styles = StyleSheet.create({
    container: {
        marginBottom: spacing.m, // Default spacing
        width: '100%',
    },
    label: {
        fontSize: typography.size.s,
        fontWeight: typography.weight.medium,
        marginBottom: spacing.s,
        marginLeft: spacing.xs,
    },
    inputContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        borderRadius: spacing.radius.m,
        height: 56, // Requested height
        paddingHorizontal: spacing.m,
    },
    input: {
        flex: 1,
        height: '100%',
        fontSize: typography.size.m,
    },
    leftIcon: {
        marginRight: spacing.m,
    },
    rightIcon: {
        marginLeft: spacing.m,
    }
});

export default Input;
