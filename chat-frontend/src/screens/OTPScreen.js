import React, { useState } from 'react';
import { View, Text, StyleSheet, KeyboardAvoidingView, Platform } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import Input from '../components/Input';
import Button from '../components/Button';
import { useAuth } from '../context/AuthContext';
import { useTheme } from '../context/ThemeContext';
import { client } from '../api/client';

const OTPScreen = ({ navigation, route }) => {
    const [code, setCode] = useState('');
    const [loading, setLoading] = useState(false);
    const { register } = useAuth();
    const { theme } = useTheme();

    // Get data passed from Register screen
    const { email, name, password } = route.params || {};

    const handleVerify = async () => {
        if (!code) {
            alert('Please enter the OTP code');
            return;
        }

        setLoading(true);
        try {
            const res = await client.post('/auth/verify-otp', { email, code });
            
            if (res.data.valid) {
                if (name && password) {
                    const success = await register(email, password, name);
                    if (!success) {
                        alert('Registration failed. Please try again.');
                    }
                }
            } else {
                alert('Invalid Code');
            }
        } catch (err) {
            alert(err.response?.data?.msg || 'Verification failed. Please try again.');
        } finally {
            setLoading(false);
        }
    };

    return (
        <SafeAreaView style={[styles.container, { backgroundColor: theme.background }]}>
            <KeyboardAvoidingView
                behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
                style={styles.keyboardView}
            >
                <View style={styles.content}>
                    <View style={styles.header}>
                        <Text style={[styles.title, { color: theme.text }]}>Verification</Text>
                        <Text style={[styles.subtitle, { color: theme.textSecondary }]}>Enter the code sent to {email || 'your email'}</Text>
                    </View>

                    <View style={styles.form}>
                        <Input
                            label="OTP Code"
                            placeholder="123456"
                            value={code}
                            onChangeText={setCode}
                            keyboardType="number-pad"
                            style={{ textAlign: 'center' }}
                            theme={theme}
                        />

                        <View style={styles.spacer} />

                        <Button
                            title="Verify & Continue"
                            onPress={handleVerify}
                            loading={loading}
                            theme={theme}
                        />
                    </View>
                </View>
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
    content: {
        flex: 1,
        padding: 24,
        justifyContent: 'center',
    },
    header: {
        marginBottom: 32,
        alignItems: 'center',
    },
    title: {
        fontSize: 24,
        fontWeight: 'bold',
        marginBottom: 8,
    },
    subtitle: {
        fontSize: 16,
    },
    form: {
        width: '100%',
    },
    spacer: {
        height: 24,
    },
});

export default OTPScreen;
