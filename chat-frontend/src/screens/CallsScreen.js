import React, { useState } from 'react';
import { View, Text, StyleSheet, FlatList, TouchableOpacity, Image } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Phone, Video, ArrowUpRight, ArrowDownLeft, Plus } from 'lucide-react-native';
import { useTheme } from '../context/ThemeContext';
import { spacing, typography } from '../theme';

const MOCK_CALLS = [
    { id: '1', name: 'Raheel Ahmad', status: 'missed', time: '(3) 6 Minutes Ago', type: 'audio', avatar: 'https://i.pravatar.cc/150?u=12' },
    { id: '2', name: 'Salwa Batool', status: 'outgoing', time: '(3) 9 Minutes Ago', type: 'video', avatar: 'https://i.pravatar.cc/150?u=13' },
    { id: '3', name: 'Raheel Ahmad', status: 'missed', time: '(3) 6 Minutes Ago', type: 'audio', avatar: 'https://i.pravatar.cc/150?u=12' },
    { id: '4', name: 'Salwa Batool', status: 'outgoing', time: '(3) 9 Minutes Ago', type: 'video', avatar: 'https://i.pravatar.cc/150?u=13' },
    { id: '5', name: 'Raheel Ahmad', status: 'missed', time: '(3) 6 Minutes Ago', type: 'audio', avatar: 'https://i.pravatar.cc/150?u=12' },
    { id: '6', name: 'Raheel Ahmad', status: 'missed', time: '(3) 6 Minutes Ago', type: 'audio', avatar: 'https://i.pravatar.cc/150?u=12' },
];

const CallItem = ({ item, theme, navigation }) => (
    <View style={[styles.callItem, { borderBottomColor: 'rgba(0,0,0,0.05)' }]}>
        <View style={styles.avatarContainer}>
            <Image source={{ uri: item.avatar }} style={styles.avatar} />
        </View>

        <View style={styles.callContent}>
            <Text style={[styles.name, { color: theme.text }]}>{item.name}</Text>
            <View style={styles.statusContainer}>
                {item.status === 'outgoing' && <ArrowUpRight size={16} color={theme.online} style={styles.icon} />}
                {item.status === 'incoming' && <ArrowDownLeft size={16} color={theme.online} style={styles.icon} />}
                {item.status === 'missed' && <ArrowDownLeft size={16} color={theme.danger} style={styles.icon} />}

                <Text style={[styles.statusText, { color: theme.textSecondary }]}>
                    {item.time}
                </Text>
            </View>
        </View>

        <TouchableOpacity
            style={styles.callAction}
            onPress={() => navigation.navigate('Call', { name: item.name, avatar: item.avatar, type: item.type })}
        >
            {item.type === 'audio' ? (
                <Phone size={24} color={theme.online} /> // Using 'online' (Green/Success) to match design functionality if preferred, or primary blue. 
                // Design has green icons. I should check if user wants blue icons here too. 
                // "shoulg in my curren app blue color" -> I should use theme.primary (Blue) instead of green.
            ) : (
                <Video size={24} color={theme.online} /> // Changing to theme.primary below for logic
            )}
        </TouchableOpacity>
    </View>
);

const CallsScreen = ({ navigation }) => {
    const { theme } = useTheme();

    return (
        <SafeAreaView style={[styles.container, { backgroundColor: theme.background }]}>
            {/* Header */}
            <View style={styles.header}>
                <Text style={[styles.headerTitle, { color: theme.text }]}>Recent</Text>
            </View>

            {/* Content */}
            <FlatList
                data={MOCK_CALLS}
                keyExtractor={item => item.id}
                renderItem={({ item }) => (
                    <View style={[styles.callItem, { borderBottomColor: 'rgba(0,0,0,0.05)' }]}>
                        <View style={styles.avatarContainer}>
                            <Image source={{ uri: item.avatar }} style={styles.avatar} />
                        </View>

                        <View style={styles.callContent}>
                            <Text style={[styles.name, { color: theme.text }]}>{item.name}</Text>
                            <View style={styles.statusContainer}>
                                {item.status === 'outgoing' && <ArrowUpRight size={16} color={theme.online} style={styles.icon} />}
                                {item.status === 'incoming' && <ArrowDownLeft size={16} color={theme.online} style={styles.icon} />}
                                {item.status === 'missed' && <ArrowDownLeft size={16} color={theme.danger} style={styles.icon} />}

                                <Text style={[styles.statusText, { color: theme.textSecondary }]}>
                                    {item.time}
                                </Text>
                            </View>
                        </View>

                        <TouchableOpacity
                            style={styles.callAction}
                            onPress={() => navigation.navigate('Call', { name: item.name, avatar: item.avatar, type: item.type })}
                        >
                            {item.type === 'audio' ? (
                                <Phone size={24} color={theme.primary} />
                            ) : (
                                <Video size={24} color={theme.primary} />
                            )}
                        </TouchableOpacity>
                    </View>
                )}
                contentContainerStyle={styles.listContent}
            />
        </SafeAreaView>
    );
};

const styles = StyleSheet.create({
    container: {
        flex: 1,
    },
    header: {
        paddingHorizontal: spacing.l,
        paddingTop: spacing.l,
        paddingBottom: spacing.s,
    },
    headerTitle: {
        fontSize: 28,
        fontWeight: 'bold',
    },
    listContent: {
        paddingHorizontal: spacing.l,
        paddingBottom: 80,
    },
    callItem: {
        flexDirection: 'row',
        alignItems: 'center',
        paddingVertical: spacing.m,
        // No border
    },
    avatarContainer: {
        marginRight: spacing.m,
    },
    avatar: {
        width: 50,
        height: 50,
        borderRadius: 25,
    },
    callContent: {
        flex: 1,
    },
    name: {
        fontSize: typography.size.m,
        fontWeight: typography.weight.bold,
        marginBottom: 4,
    },
    statusContainer: {
        flexDirection: 'row',
        alignItems: 'center',
    },
    icon: {
        marginRight: 4,
    },
    statusText: {
        fontSize: typography.size.s,
    },
    callAction: {
        padding: spacing.s,
    },
});

export default CallsScreen;
