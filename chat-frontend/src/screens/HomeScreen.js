import React, { useState, useEffect, useCallback } from 'react';
import { View, Text, StyleSheet, FlatList, TouchableOpacity, Image, TextInput } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Search } from 'lucide-react-native'; // Removed MoreVertical from header
import { useChat } from '../context/ChatContext';
import { useTheme } from '../context/ThemeContext';
import { spacing, typography, shadows } from '../theme';

const ChatItem = ({ item, onPress, theme }) => {
    // Determine if online (simulated for now)
    const isOnline = item.online || Math.random() > 0.5;

    return (
        <TouchableOpacity
            style={[styles.chatItem, { borderBottomColor: 'rgba(0,0,0,0.05)' }]} // Very subtle border
            onPress={onPress}
            activeOpacity={0.7}
        >
            <View style={styles.avatarContainer}>
                <Image source={{ uri: item.avatar }} style={styles.avatar} />
                {isOnline && <View style={[styles.onlineIndicator, { backgroundColor: theme.online, borderColor: theme.background }]} />}
            </View>

            <View style={styles.chatContent}>
                <View style={styles.chatHeader}>
                    <Text style={[styles.name, { color: theme.text }]}>{item.name}</Text>
                    {item.unread > 0 ? (
                        <Text style={[styles.time, { color: theme.textSecondary }]}>New</Text>
                    ) : (
                        <Text style={[styles.time, { color: theme.textSecondary }]}>{item.time}</Text>
                    )}
                </View>
                <View style={styles.chatFooter}>
                    {item.isTyping ? (
                        <Text
                            style={[
                                styles.message,
                                {
                                    color: theme.primary,
                                    fontWeight: typography.weight.bold
                                }
                            ]}
                            numberOfLines={1}
                        >
                            typing...
                        </Text>
                    ) : (
                        <Text
                            style={[
                                styles.message,
                                {
                                    color: item.unread > 0 ? theme.text : theme.textSecondary,
                                    fontWeight: item.unread > 0 ? typography.weight.medium : typography.weight.regular
                                }
                            ]}
                            numberOfLines={1}
                        >
                            {item.message}
                        </Text>
                    )}
                    {item.unread > 0 && (
                        <View style={[styles.badge, { backgroundColor: theme.primary }]}>
                            <Text style={styles.badgeText}>{item.unread}</Text>
                        </View>
                    )}
                    {item.unread === 0 && (
                        // Placeholder for read receipt checkmarks if needed, matching design image 1 (green checks) -> blue
                        // using a simple text or icon could work, but image 1 shows time on right, checkmarks next to time?
                        // Actually Image 1 shows time on Right top, and unread badge on Right bottom.
                        // Im implementing that structure.
                        null
                    )}
                </View>
            </View>
        </TouchableOpacity>
    );
};

const HomeScreen = ({ navigation }) => {
    const { chats, fetchChats } = useChat();
    const { theme } = useTheme();
    const [searchQuery, setSearchQuery] = useState('');

    useEffect(() => {
        fetchChats();
    }, [fetchChats]);

    const renderItem = useCallback(({ item }) => (
        <ChatItem
            item={item}
            onPress={() => navigation.navigate('Chat', { chatId: item.id, user: item.otherUser || { name: item.name, avatar: item.avatar } })}
            theme={theme}
        />
    ), [theme, navigation]);

    const filteredChats = chats.filter(chat =>
        chat.name.toLowerCase().includes(searchQuery.toLowerCase())
    );

    return (
        <SafeAreaView style={[styles.container, { backgroundColor: theme.background }]}>
            {/* Header */}
            <View style={styles.header}>
                <Text style={[styles.headerTitle, { color: theme.text }]}>Chats</Text>
            </View>

            {/* Search Bar */}
            <View style={styles.searchContainer}>
                <View style={[styles.searchBar, { backgroundColor: theme.surface }]}>
                    <Search size={20} color={theme.textSecondary} style={{ marginRight: spacing.s }} />
                    <TextInput
                        placeholder="Search"
                        placeholderTextColor={theme.textSecondary}
                        style={[styles.searchInput, { color: theme.text }]}
                        value={searchQuery}
                        onChangeText={setSearchQuery}
                    />
                </View>
            </View>

            {/* Content */}
            <FlatList
                data={filteredChats}
                keyExtractor={item => item.id.toString()}
                renderItem={renderItem}
                contentContainerStyle={styles.listContent}
                ListEmptyComponent={() => (
                    <View style={{ alignItems: 'center', marginTop: 50 }}>
                        <Text style={{ color: theme.textSecondary }}>No chats yet</Text>
                    </View>
                )}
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
        fontSize: 28, // Matches the large bold "Chats"
        fontWeight: 'bold',
    },
    searchContainer: {
        paddingHorizontal: spacing.l,
        marginBottom: spacing.m,
    },
    searchBar: {
        flexDirection: 'row',
        alignItems: 'center',
        height: 48,
        borderRadius: 24, // Rounded pill shape
        paddingHorizontal: spacing.m,
    },
    searchInput: {
        flex: 1,
        fontSize: typography.size.m,
    },
    listContent: {
        paddingHorizontal: spacing.l,
        paddingBottom: 80,
    },
    chatItem: {
        flexDirection: 'row',
        alignItems: 'center',
        paddingVertical: spacing.m,
        // No explicit border bottom as per clean design, or very subtle
    },
    avatarContainer: {
        position: 'relative',
        marginRight: spacing.m,
    },
    avatar: {
        width: 60,
        height: 60,
        borderRadius: 30,
    },
    onlineIndicator: {
        position: 'absolute',
        bottom: 2,
        right: 2,
        width: 14,
        height: 14,
        borderRadius: 7,
        borderWidth: 2,
    },
    chatContent: {
        flex: 1,
        justifyContent: 'center',
    },
    chatHeader: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        marginBottom: 4,
        alignItems: 'center',
    },
    name: {
        fontSize: typography.size.l,
        fontWeight: typography.weight.bold,
    },
    time: {
        fontSize: typography.size.s,
    },
    chatFooter: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
    },
    message: {
        fontSize: typography.size.m,
        flex: 1,
        marginRight: spacing.s,
    },
    badge: {
        borderRadius: 10,
        minWidth: 20,
        height: 20,
        alignItems: 'center',
        justifyContent: 'center',
        paddingHorizontal: 6,
    },
    badgeText: {
        color: '#FFFFFF',
        fontSize: 10,
        fontWeight: typography.weight.bold,
    }
});

export default HomeScreen;
