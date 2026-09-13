import React, { useState } from 'react';
import { View, Text, StyleSheet, KeyboardAvoidingView, Platform, ScrollView, TouchableOpacity } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { User, Mail, Lock, Eye, EyeOff, ArrowLeft, MoreHorizontal, Check } from 'lucide-react-native';
import Input from '../components/Input';
import { useAuth } from '../context/AuthContext';
import { useTheme } from '../context/ThemeContext';
import { spacing, typography } from '../theme';
import { client } from '../api/client';

const RegisterScreen = ({ navigation }) => {
    const [name, setName] = useState('');
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    const [showPassword, setShowPassword] = useState(false);
    const [termsAccepted, setTermsAccepted] = useState(false);

    const { register } = useAuth();
    const [loading, setLoading] = useState(false);
    const { theme } = useTheme();

    const handleRegister = async () => {
        if (!name || !email || !password) {
            alert('Please fill in all fields');
            return;
        }
        if (!termsAccepted) {
            alert('Please accept the Terms of Service');
            return;
        }

        setLoading(true);
        try {
            await client.post('/auth/send-otp', { email });
            setLoading(false);
            navigation.navigate('OTP', { email, name, password });
        } catch (err) {
            setLoading(false);
            alert(err.response?.data?.msg || 'Failed to send verification code. Please try again.');
        }
    };

    return (
        <SafeAreaView style={[styles.container, { backgroundColor: theme.background }]}>
            <KeyboardAvoidingView
                behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
                style={styles.keyboardView}
            >
                <ScrollView contentContainerStyle={styles.scrollContent} showsVerticalScrollIndicator={false}>

                    {/* Header */}
                    <View style={styles.header}>
                        <TouchableOpacity
                            onPress={() => navigation.goBack()}
                            style={[
                                styles.backButton,
                                { backgroundColor: theme.surface }
                            ]}
                        >
                            <ArrowLeft size={24} color={theme.text} />
                        </TouchableOpacity>
                        <Text style={[styles.headerTitle, { color: theme.text }]}>Create Account</Text>
                        <View style={{ width: 40 }} />
                    </View>

                    <View style={styles.form}>
                        {/* Full Name */}
                        <Text style={[styles.label, { color: theme.textSecondary }]}>FULL NAME</Text>
                        <Input
                            placeholder="John Doe"
                            value={name}
                            onChangeText={setName}
                            leftIcon={<User size={20} color={theme.textSecondary} />}
                            style={styles.inputSpacing}
                        />

                        {/* Email Address */}
                        <Text style={[styles.label, { color: theme.textSecondary }]}>EMAIL ADDRESS</Text>
                        <Input
                            placeholder="name@example.com"
                            value={email}
                            onChangeText={setEmail}
                            leftIcon={<Mail size={20} color={theme.textSecondary} />}
                            style={styles.inputSpacing}
                        />

                        {/* Password */}
                        <Text style={[styles.label, { color: theme.textSecondary }]}>PASSWORD</Text>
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
                            style={styles.inputSpacing}
                        />

                        {/* Terms & Privacy */}
                        <View style={styles.termsContainer}>
                            <TouchableOpacity
                                onPress={() => setTermsAccepted(!termsAccepted)}
                                style={[
                                    styles.checkbox,
                                    {
                                        borderColor: theme.textSecondary,
                                        backgroundColor: termsAccepted ? theme.primary : 'transparent'
                                    }
                                ]}
                            >
                                {termsAccepted && <Check size={14} color="#FFF" />}
                            </TouchableOpacity>
                            <Text style={[styles.termsText, { color: theme.textSecondary }]}>
                                By creating an account, you agree to our {'\n'}
                                <Text style={{ color: theme.primary }}>Terms of Service</Text> and <Text style={{ color: theme.primary }}>Privacy Policy</Text>
                            </Text>
                        </View>

                        {/* Create Account Button */}
                        <TouchableOpacity
                            style={[
                                styles.createButton,
                                {
                                    backgroundColor: theme.primary,
                                    shadowColor: theme.primary,
                                }
                            ]}
                            onPress={handleRegister}
                            disabled={loading}
                            activeOpacity={0.9}
                        >
                            <Text style={styles.createButtonText}>
                                {loading ? 'Creating Account...' : 'Create Account'}
                            </Text>
                        </TouchableOpacity>

                        {/* Divider */}
                        <View style={styles.dividerContainer}>
                            <Text style={[styles.dividerText, { color: theme.textSecondary }]}>OR CONTINUE WITH</Text>
                        </View>

                        {/* Social Buttons */}
                        <View style={styles.socialContainer}>
                            <TouchableOpacity style={[
                                styles.socialButton,
                                { backgroundColor: theme.surface, borderColor: theme.border }
                            ]}>
                                <Text style={{ color: '#EA4335', fontWeight: 'bold', fontSize: 18 }}>G</Text>
                            </TouchableOpacity>

                            <TouchableOpacity style={[
                                styles.socialButton,
                                { backgroundColor: theme.surface, borderColor: theme.border }
                            ]}>
                                <Text style={{ color: '#A2AAAD', fontWeight: 'bold', fontSize: 18 }}>🍎</Text>
                            </TouchableOpacity>

                            <TouchableOpacity style={[
                                styles.socialButton,
                                { backgroundColor: theme.surface, borderColor: theme.border }
                            ]}>
                                <MoreHorizontal size={24} color={theme.textSecondary} />
                            </TouchableOpacity>
                        </View>

                        {/* Footer */}
                        <View style={styles.footer}>
                            <Text style={{ color: theme.textSecondary }}>Already have an account? </Text>
                            <TouchableOpacity onPress={() => navigation.navigate('Login')}>
                                <Text style={{ color: theme.primary, fontWeight: typography.weight.bold }}>Log in</Text>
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
    },
    header: {
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'space-between',
        marginBottom: spacing.l,
        marginTop: spacing.s,
    },
    backButton: {
        width: 40,
        height: 40,
        borderRadius: 20,
        justifyContent: 'center',
        alignItems: 'center',
    },
    headerTitle: {
        fontSize: typography.size.l,
        fontWeight: typography.weight.bold,
    },
    form: {
        width: '100%',
    },
    label: {
        fontSize: typography.size.xs,
        fontWeight: typography.weight.bold,
        marginBottom: spacing.s,
        letterSpacing: 0.5,
        marginLeft: spacing.xs,
        opacity: 0.8,
    },
    inputSpacing: {
        marginBottom: spacing.l,
    },
    termsContainer: {
        flexDirection: 'row',
        alignItems: 'flex-start',
        marginBottom: spacing.l,
        marginTop: spacing.xs,
    },
    checkbox: {
        width: 20,
        height: 20,
        borderRadius: 6,
        borderWidth: 1.5,
        marginRight: spacing.m,
        marginTop: 2,
        justifyContent: 'center',
        alignItems: 'center',
    },
    termsText: {
        flex: 1,
        fontSize: 13,
        lineHeight: 20,
    },
    createButton: {
        paddingVertical: 14,
        borderRadius: spacing.radius.xl,
        alignItems: 'center',
        marginBottom: spacing.l,
        shadowOffset: { width: 0, height: 4 },
        shadowOpacity: 0.3,
        shadowRadius: 10,
        elevation: 5,
    },
    createButtonText: {
        color: '#FFFFFF',
        fontSize: typography.size.m,
        fontWeight: typography.weight.bold,
    },
    dividerContainer: {
        alignItems: 'center',
        marginBottom: spacing.l,
    },
    dividerText: {
        fontSize: typography.size.xs,
        fontWeight: typography.weight.medium,
        letterSpacing: 1,
    },
    socialContainer: {
        flexDirection: 'row',
        justifyContent: 'center',
        gap: spacing.m, // Uses gap if supported, otherwise margins
        marginBottom: spacing.l,
    },
    socialButton: {
        width: 50,
        height: 50,
        borderRadius: 25,
        justifyContent: 'center',
        alignItems: 'center',
        borderWidth: 1,
    },
    footer: {
        flexDirection: 'row',
        justifyContent: 'center',
        marginBottom: spacing.xl,
    },
});

export default RegisterScreen;
