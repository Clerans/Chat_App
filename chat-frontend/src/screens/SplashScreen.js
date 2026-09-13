import React, { useEffect, useRef } from 'react';
import { View, Image, Text, StyleSheet, Animated, Easing, Dimensions } from 'react-native';
import { useTheme } from '../context/ThemeContext';
import { spacing, typography } from '../theme';

const SplashScreen = ({ navigation }) => {
    const fadeAnim = useRef(new Animated.Value(0)).current;
    const floatAnim = useRef(new Animated.Value(0)).current;
    const progressAnim = useRef(new Animated.Value(0)).current;
    const { theme } = useTheme();

    useEffect(() => {
        // Parallel animations
        Animated.parallel([
            // Fade In Logo & Text
            Animated.timing(fadeAnim, {
                toValue: 1,
                duration: 1000,
                useNativeDriver: true,
                easing: Easing.out(Easing.ease),
            }),
            // Progress Bar
            Animated.timing(progressAnim, {
                toValue: 1,
                duration: 2500, // Simulate loading time
                useNativeDriver: false, // Width cannot use native driver
                easing: Easing.inOut(Easing.ease),
            })
        ]).start(() => {
            // Navigate after animation (simulated)
            setTimeout(() => {
                // Navigation logic usually handled in AppNavigator or verified auth
            }, 500);
        });

        // Continuous Floating Animation
        Animated.loop(
            Animated.sequence([
                Animated.timing(floatAnim, {
                    toValue: -10,
                    duration: 1500,
                    useNativeDriver: true,
                    easing: Easing.inOut(Easing.sin),
                }),
                Animated.timing(floatAnim, {
                    toValue: 0,
                    duration: 1500,
                    useNativeDriver: true,
                    easing: Easing.inOut(Easing.sin),
                })
            ])
        ).start();
    }, []);

    const width = progressAnim.interpolate({
        inputRange: [0, 1],
        outputRange: ['0%', '80%'] // Max width 80% of screen
    });

    return (
        <View style={[styles.container, { backgroundColor: theme.background }]}>
            {/* Soft Radial Glow (Simulated with View) */}
            <View style={[
                styles.glow,
                {
                    backgroundColor: theme.primary,
                    shadowColor: theme.primary
                }
            ]} />

            <Animated.View style={{
                opacity: fadeAnim,
                alignItems: 'center',
                transform: [{ translateY: floatAnim }]
            }}>
                <Image
                    source={{ uri: 'https://cdn-icons-png.flaticon.com/512/134/134937.png' }}
                    style={[styles.logo, { tintColor: theme.primary }]}
                />
                <Text style={[styles.title, { color: theme.text }]}>Chat App</Text>
                <Text style={[styles.subtitle, { color: theme.textSecondary }]}>Simple. Secure. Reliable.</Text>
            </Animated.View>

            {/* Custom Progress Bar */}
            <View style={[styles.progressContainer, { backgroundColor: theme.surface }]}>
                <Animated.View style={[
                    styles.progressBar,
                    {
                        width: width,
                        backgroundColor: theme.primary
                    }
                ]} />
            </View>
        </View>
    );
};

const styles = StyleSheet.create({
    container: {
        flex: 1,
        justifyContent: 'center',
        alignItems: 'center',
    },
    glow: {
        position: 'absolute',
        width: 200,
        height: 200,
        borderRadius: 100,
        opacity: 0.15,
        shadowOffset: { width: 0, height: 0 },
        shadowOpacity: 0.8,
        shadowRadius: 50,
        elevation: 20, // Android glow
    },
    logo: {
        width: 100,
        height: 100,
        marginBottom: spacing.l,
    },
    title: {
        fontSize: typography.size.xxl,
        fontWeight: 'bold',
        marginBottom: spacing.s,
        letterSpacing: 1,
    },
    subtitle: {
        fontSize: typography.size.s,
        letterSpacing: 0.5,
        opacity: 0.8,
    },
    progressContainer: {
        position: 'absolute',
        bottom: 50,
        width: '60%',
        height: 4,
        borderRadius: 2,
        overflow: 'hidden',
    },
    progressBar: {
        height: '100%',
        borderRadius: 2,
    }
});

export default SplashScreen;
