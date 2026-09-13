import React, { useState } from 'react';
import { View, Text, StyleSheet, KeyboardAvoidingView, Platform, ScrollView, TouchableOpacity } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Mail, Lock, Eye, EyeOff, MessageSquare } from 'lucide-react-native';
import Input from '../components/Input';
import { useAuth } from '../context/AuthContext';
import { useTheme } from '../context/ThemeContext';
import { spacing, typography } from '../theme';

const LoginScreen = ({ navigation }) => {
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    const [showPassword, setShowPassword] = useState(false);
    const { login } = useAuth();
    const { theme } = useTheme();
    const [loading, setLoading] = useState(false);

    const handleLogin = async () => {
        setLoading(true);
        // Simulate network delay for smooth UX
        setTimeout(async () => {
            const success = await login(email, password);
            setLoading(false);
            if (!success) {
                alert('Login failed. Please try again.');
            }
        }, 1000);
    };

    return (
        <SafeAreaView style={[styles.container, { backgroundColor: theme.background }]}>
            <KeyboardAvoidingView
                behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
                style={styles.keyboardView}
            >
                <ScrollView contentContainerStyle={styles.scrollContent} showsVerticalScrollIndicator={false}>

                    {/* Header Logo */}
                    <View style={styles.header}>
                        <View style={[styles.logoContainer, { backgroundColor: theme.primary, shadowColor: theme.primary }]}>
                            <MessageSquare size={32} color="#FFFFFF" fill="#FFFFFF" />
                        </View>
                        <Text style={[styles.title, { color: theme.text }]}>Welcome Back</Text>
                        <Text style={[styles.subtitle, { color: theme.textSecondary }]}>
                            Please enter your details to sign in
                        </Text>
                    </View>

                    <View style={styles.form}>
                        {/* Email Input */}
                        <Input
                            label="Email Address"
                            placeholder="name@company.com"
                            value={email}
                            onChangeText={setEmail}
                            leftIcon={<Mail size={20} color={theme.textSecondary} />}
                            style={styles.inputSpacing}
                        />

                        {/* Password Input */}
                        <View style={styles.passwordHeader}>
                            <Text style={[styles.inputLabel, { color: theme.textSecondary }]}>Password</Text>
                            <TouchableOpacity>
                                <Text style={[styles.forgotPassword, { color: theme.primary }]}>Forgot?</Text>
                            </TouchableOpacity>
                        </View>
                        <Input
                            placeholder="........"
                            value={password}
                            onChangeText={setPassword}
                            secureTextEntry={!showPassword}
                            leftIcon={<Lock size={20} color={theme.textSecondary} />}
                            rightIcon={showPassword ?
                                <EyeOff size={20} color={theme.textSecondary} /> :
                                <Eye size={20} color={theme.textSecondary} />
                            }
                            onRightIconPress={() => setShowPassword(!showPassword)}
                            style={styles.passwordInput}
                        />

                        {/* Sign In Button */}
                        <TouchableOpacity
                            style={[
                                styles.loginButton,
                                {
                                    backgroundColor: theme.primary,
                                    shadowColor: theme.primary,
                                }
                            ]}
                            onPress={handleLogin}
                            disabled={loading}
                            activeOpacity={0.9}
                        >
                            <Text style={styles.loginButtonText}>
                                {loading ? 'Signing In...' : 'Sign In'}
                            </Text>
                        </TouchableOpacity>

                        {/* Divider */}
                        <View style={styles.dividerContainer}>
                            <View style={[styles.dividerLine, { backgroundColor: theme.border }]} />
                            <Text style={[styles.dividerText, { color: theme.textSecondary }]}>OR CONTINUE WITH</Text>
                            <View style={[styles.dividerLine, { backgroundColor: theme.border }]} />
                        </View>

                        {/* Social Buttons */}
                        <View style={styles.socialContainer}>
                            <TouchableOpacity style={[styles.socialButton, { borderColor: theme.border, backgroundColor: theme.surface }]}>
                                <View style={{ flexDirection: 'row', alignItems: 'center' }}>
                                    <Text style={{ color: '#EA4335', fontWeight: 'bold', fontSize: 18, marginRight: 8 }}>G</Text>
                                    <Text style={{ color: theme.text, fontWeight: typography.weight.medium }}>Google</Text>
                                </View>
                            </TouchableOpacity>
                            <View style={{ width: spacing.m }} />
                            <TouchableOpacity style={[styles.socialButton, { borderColor: theme.border, backgroundColor: theme.surface }]}>
                                <View style={{ flexDirection: 'row', alignItems: 'center' }}>
                                    <Text style={{ color: '#A2AAAD', fontWeight: 'bold', fontSize: 18, marginRight: 8 }}>🍎</Text>
                                    <Text style={{ color: theme.text, fontWeight: typography.weight.medium }}>Apple</Text>
                                </View>
                            </TouchableOpacity>
                        </View>

                        {/* Footer */}
                        <View style={styles.footer}>
                            <Text style={{ color: theme.textSecondary }}>Don't have an account? </Text>
                            <TouchableOpacity onPress={() => navigation.navigate('Register')}>
                                <Text style={{ color: theme.primary, fontWeight: typography.weight.bold }}>Create Account</Text>
                            </TouchableOpacity>
                        </View>
                    </View>
                </ScrollView>
            </KeyboardAvoidingView>
        </SafeAreaView>
    );
};

const styles = StyleSheet.create({
    container: {
        flex: 1,
    },
    keyboardView: {
        flex: 1,
    },
    scrollContent: {
        flexGrow: 1,
        padding: spacing.l,
        justifyContent: 'center',
    },
    header: {
        alignItems: 'center',
        marginBottom: spacing.xxl,
    },
    logoContainer: {
        width: 80,
        height: 80,
        borderRadius: spacing.radius.round,
        justifyContent: 'center',
        alignItems: 'center',
        marginBottom: spacing.l,
        shadowOffset: { width: 0, height: 10 },
        shadowOpacity: 0.3,
        shadowRadius: 20,
        elevation: 10,
    },
    title: {
        fontSize: 28, // Customized size
        fontWeight: typography.weight.bold,
        marginBottom: spacing.s,
    },
    subtitle: {
        fontSize: typography.size.m,
    },
    form: {
        width: '100%',
    },
    inputSpacing: {
        marginBottom: spacing.l,
    },
    passwordHeader: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        marginBottom: spacing.s,
        paddingHorizontal: spacing.xs,
    },
    inputLabel: {
        fontSize: typography.size.s,
        fontWeight: typography.weight.medium,
    },
    forgotPassword: {
        fontSize: typography.size.s,
        fontWeight: typography.weight.medium,
    },
    passwordInput: {
        marginBottom: spacing.xl,
    },
    loginButton: {
        paddingVertical: 16,
        borderRadius: spacing.radius.m,
        alignItems: 'center',
        marginBottom: spacing.xl,
        shadowOffset: { width: 0, height: 4 },
        shadowOpacity: 0.3,
        shadowRadius: 10,
        elevation: 5,
    },
    loginButtonText: {
        color: '#FFFFFF',
        fontSize: typography.size.m,
        fontWeight: typography.weight.bold,
    },
    dividerContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        marginBottom: spacing.xl,
    },
    dividerLine: {
        flex: 1,
        height: 1,
    },
    dividerText: {
        marginHorizontal: spacing.m,
        fontSize: typography.size.xs,
        fontWeight: typography.weight.medium,
        letterSpacing: 1,
    },
    socialContainer: {
        flexDirection: 'row',
        marginBottom: spacing.xl,
    },
    socialButton: {
        flex: 1,
        height: 50,
        borderRadius: spacing.radius.m,
        borderWidth: 1,
        justifyContent: 'center',
        alignItems: 'center',
    },
    footer: {
        flexDirection: 'row',
        justifyContent: 'center',
    },
});

export default LoginScreen;
