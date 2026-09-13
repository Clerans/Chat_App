import React, { useState, useEffect } from 'react';
import { View, Text, StyleSheet, Image, TouchableOpacity, Dimensions } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Mic, MicOff, Phone, Video as VideoIcon, VideoOff, Volume2, ArrowLeft } from 'lucide-react-native';
import { useTheme } from '../context/ThemeContext';
import { spacing, typography, shadows } from '../theme';

const { width, height } = Dimensions.get('window');

const CallScreen = ({ route, navigation }) => {
    const { name, avatar, type } = route.params || { name: "Jane Cooper", avatar: "https://i.pravatar.cc/150?u=10", type: "audio" };
    const { theme } = useTheme();

    const [isMuted, setIsMuted] = useState(false);
    const [isVideo, setIsVideo] = useState(type === 'video');
    const [isSpeaker, setIsSpeaker] = useState(false);
    const [durationSecs, setDurationSecs] = useState(0);

    useEffect(() => {
        const timer = setInterval(() => {
            setDurationSecs(prev => prev + 1);
        }, 1000);
        return () => clearInterval(timer);
    }, []);

    const formatTime = (seconds) => {
        const mins = Math.floor(seconds / 60);
        const secs = seconds % 60;
        return `${mins < 10 ? '0' : ''}${mins}:${secs < 10 ? '0' : ''}${secs}`;
    };

    const handleEndCall = () => {
        navigation.goBack();
    };

    return (
        <View style={styles.container}>
            {/* Background Image with Blur/Overlay */}
            <Image
                source={{ uri: avatar }}
                style={styles.backgroundImage}
                blurRadius={20}
            />
            <View style={[styles.overlay]} />

            <SafeAreaView style={styles.safeArea}>
                {/* Header */}
                <View style={styles.header}>
                    <TouchableOpacity onPress={() => navigation.goBack()} style={styles.backButton}>
                        <ArrowLeft size={24} color="#FFFFFF" />
                    </TouchableOpacity>
                    <Text style={styles.encryptedText}>End-to-end Encrypted</Text>
                    <View style={{ width: 24 }} />
                </View>

                {/* User Info */}
                <View style={styles.userInfo}>
                    <View style={[
                        styles.avatarContainer,
                        {
                            borderColor: theme.primary,
                            shadowColor: theme.primary
                        }
                    ]}>
                        <Image source={{ uri: avatar }} style={styles.avatar} />
                    </View>
                    <Text style={styles.userName}>{name}</Text>
                    <Text style={styles.callStatus}>{formatTime(durationSecs)}</Text>
                </View>

                {/* Call Controls */}
                <View style={styles.controlsContainer}>
                    <View style={styles.controlsRow}>
                        <TouchableOpacity
                            style={[
                                styles.controlButton,
                                { backgroundColor: isMuted ? '#FFFFFF' : 'rgba(255,255,255,0.15)' }
                            ]}
                            onPress={() => setIsMuted(!isMuted)}
                        >
                            {isMuted ? (
                                <MicOff size={28} color="#000000" />
                            ) : (
                                <Mic size={28} color="#FFFFFF" />
                            )}
                        </TouchableOpacity>

                        <TouchableOpacity
                            style={[
                                styles.controlButton,
                                { backgroundColor: isVideo ? '#FFFFFF' : 'rgba(255,255,255,0.15)' }
                            ]}
                            onPress={() => setIsVideo(!isVideo)}
                        >
                            {isVideo ? (
                                <VideoIcon size={28} color="#000000" />
                            ) : (
                                <VideoOff size={28} color="#FFFFFF" />
                            )}
                        </TouchableOpacity>

                        <TouchableOpacity
                            style={[
                                styles.controlButton,
                                { backgroundColor: isSpeaker ? '#FFFFFF' : 'rgba(255,255,255,0.15)' }
                            ]}
                            onPress={() => setIsSpeaker(!isSpeaker)}
                        >
                            <Volume2 size={28} color={isSpeaker ? "#000000" : "#FFFFFF"} />
                        </TouchableOpacity>
                    </View>

                    <TouchableOpacity
                        style={[styles.endCallButton, { backgroundColor: theme.danger }]}
                        onPress={handleEndCall}
                    >
                        <Phone size={36} color="#FFFFFF" style={{ transform: [{ rotate: '135deg' }] }} />
                    </TouchableOpacity>
                </View>
            </SafeAreaView>
        </View>
    );
};

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: '#0B141F',
    },
    backgroundImage: {
        position: 'absolute',
        width: width,
        height: height,
        resizeMode: 'cover',
        opacity: 0.6,
    },
    overlay: {
        position: 'absolute',
        width: width,
        height: height,
        backgroundColor: 'rgba(11, 20, 31, 0.85)',
    },
    safeArea: {
        flex: 1,
        justifyContent: 'space-between',
    },
    header: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
        paddingHorizontal: spacing.l,
        paddingTop: spacing.m,
    },
    encryptedText: {
        color: 'rgba(255,255,255,0.6)',
        fontSize: typography.size.sm,
        marginTop: 4,
    },
    userInfo: {
        alignItems: 'center',
        marginTop: -60,
    },
    avatarContainer: {
        width: 160,
        height: 160,
        borderRadius: 80,
        borderWidth: 2,
        padding: 4,
        marginBottom: spacing.l,
        shadowOffset: { width: 0, height: 0 },
        shadowOpacity: 0.5,
        shadowRadius: 20,
        elevation: 10,
        justifyContent: 'center',
        alignItems: 'center',
    },
    avatar: {
        width: '100%',
        height: '100%',
        borderRadius: 80,
    },
    userName: {
        color: '#FFFFFF',
        fontSize: typography.size.xxxl,
        fontWeight: typography.weight.bold,
        marginBottom: spacing.s,
    },
    callStatus: {
        color: 'rgba(255,255,255,0.7)',
        fontSize: typography.size.l,
        fontWeight: typography.weight.medium,
        letterSpacing: 1,
    },
    controlsContainer: {
        width: '100%',
        paddingBottom: spacing.xxl * 2,
        alignItems: 'center',
    },
    controlsRow: {
        flexDirection: 'row',
        justifyContent: 'space-evenly',
        width: '100%',
        marginBottom: spacing.xxl,
        paddingHorizontal: spacing.xl,
    },
    controlButton: {
        width: 64,
        height: 64,
        borderRadius: 32,
        justifyContent: 'center',
        alignItems: 'center',
    },
    endCallButton: {
        width: 72,
        height: 72,
        borderRadius: 36,
        justifyContent: 'center',
        alignItems: 'center',
        shadowColor: '#EF4444',
        shadowOffset: { width: 0, height: 4 },
        shadowOpacity: 0.3,
        shadowRadius: 10,
        elevation: 8,
        marginTop: spacing.m,
    },
});

export default CallScreen;
