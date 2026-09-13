import React, { useState, useEffect } from 'react';
import { View, Text, StyleSheet, SectionList, TouchableOpacity, Image, TextInput, ActivityIndicator } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Search, RefreshCw, Plus, User } from 'lucide-react-native';
import { client, BASE_URL } from '../api/client';
import { useChat } from '../context/ChatContext';
import { useTheme } from '../context/ThemeContext';
import { spacing, typography, shadows } from '../theme';

const ContactItem = ({ item, onCreateChat, theme }) => {
    const avatarUri = item.profile_image 
        ? (item.profile_image.startsWith('http') ? item.profile_image : `${BASE_URL}${item.profile_image}`)
        : null;

    return (
        <View style={[styles.contactItem, { borderBottomColor: 'rgba(255,255,255,0.05)' }]}>
            {avatarUri ? (
                <Image source={{ uri: avatarUri }} style={styles.avatar} />
            ) : (
                <View style={[styles.avatar, styles.placeholderAvatar, { backgroundColor: theme.primary }]}>
                    <Text style={styles.avatarText}>{item.name.charAt(0).toUpperCase()}</Text>
                </View>
            )}

        <View style={styles.contactInfo}>
            <Text style={[styles.name, { color: theme.text }]}>{item.name}</Text>
            <Text style={[styles.detail, { color: theme.textSecondary }]}>{item.email}</Text>
        </View>

        <TouchableOpacity
            style={[
                styles.actionButton,
                { backgroundColor: theme.surface, borderColor: theme.border, borderWidth: 1 }
            ]}
            onPress={() => onCreateChat(item)}
            activeOpacity={0.8}
        >
            <Text style={[styles.actionText, { color: theme.primary }]}>Message</Text>
        </TouchableOpacity>
    </View>
    );
};

const ContactsScreen = ({ navigation }) => {
    const [rawUsers, setRawUsers] = useState([]);
    const [loading, setLoading] = useState(true);
    const [searchQuery, setSearchQuery] = useState('');
    const { createChat } = useChat();
    const { theme } = useTheme();

    const fetchContacts = async () => {
        setLoading(true);
        try {
            const res = await client.get('/auth/users');
            setRawUsers(res.data);
        } catch (err) {
            console.error('Fetch contacts failed', err);
        } finally {
            setLoading(false);
        }
    };

    useEffect(() => {
        fetchContacts();
    }, []);

    const handleCreateChat = async (user) => {
        const newChat = await createChat(user.id);
        if (newChat) {
            navigation.navigate('Chat', { chatId: newChat.id, user: newChat.otherUser || { name: user.name } });
        }
    };

    // Filter and group contacts dynamically
    const filteredUsers = rawUsers.filter(user =>
        user.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
        user.email.toLowerCase().includes(searchQuery.toLowerCase())
    );

    const sortedUsers = [...filteredUsers].sort((a, b) => a.name.localeCompare(b.name));

    const grouped = sortedUsers.reduce((acc, user) => {
        const title = user.name.charAt(0).toUpperCase();
        if (!acc[title]) {
            acc[title] = [];
        }
        acc[title].push(user);
        return acc;
    }, {});

    const sections = Object.keys(grouped).map(title => ({
        title,
        data: grouped[title]
    }));

    return (
        <SafeAreaView style={[styles.container, { backgroundColor: theme.background }]}>
            {/* Header */}
            <View style={styles.header}>
                <View style={styles.headerLeft}>
                    <View style={[styles.headerIconContainer, { backgroundColor: 'rgba(47, 107, 255, 0.1)' }]}>
                        <User size={20} color={theme.primary} />
                    </View>
                    <Text style={[styles.headerTitle, { color: theme.text }]}>Contacts</Text>
                </View>
                <TouchableOpacity
                    style={[styles.iconButton, { backgroundColor: theme.surface }]}
                    onPress={fetchContacts}
                >
                    <RefreshCw size={20} color={theme.primary} />
                </TouchableOpacity>
            </View>

            {/* Search Bar */}
            <View style={[styles.searchContainer, { backgroundColor: theme.surface }]}>
                <Search size={20} color={theme.textSecondary} style={styles.searchIcon} />
                <TextInput
                    style={[styles.searchInput, { color: theme.text }]}
                    placeholder="Search contacts..."
                    placeholderTextColor={theme.textSecondary}
                    value={searchQuery}
                    onChangeText={setSearchQuery}
                />
            </View>

            {/* Contact List */}
            {loading ? (
                <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center' }}>
                    <ActivityIndicator size="large" color={theme.primary} />
                </View>
            ) : (
                <SectionList
                    sections={sections}
                    keyExtractor={(item) => item.id.toString()}
                    renderItem={({ item }) => <ContactItem item={item} onCreateChat={handleCreateChat} theme={theme} />}
                    renderSectionHeader={({ section: { title } }) => (
                        <Text style={[styles.sectionHeader, { color: theme.primary }]}>{title}</Text>
                    )}
                    contentContainerStyle={styles.listContent}
                    stickySectionHeadersEnabled={false}
                    ListEmptyComponent={() => (
                        <View style={{ alignItems: 'center', marginTop: 50 }}>
                            <Text style={{ color: theme.textSecondary }}>No contacts found</Text>
                        </View>
                    )}
                />
            )}

            {/* FAB */}
            <TouchableOpacity
                style={[
                    styles.fab,
                    {
                        backgroundColor: theme.primary,
                        shadowColor: theme.primary,
                    }
                ]}
            >
                <Plus size={32} color="#FFFFFF" />
            </TouchableOpacity>
        </SafeAreaView>
    );
};

const styles = StyleSheet.create({
    container: {
        flex: 1,
    },
    header: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
        paddingHorizontal: spacing.l,
        paddingTop: spacing.s,
        paddingBottom: spacing.l,
    },
    headerLeft: {
        flexDirection: 'row',
        alignItems: 'center',
    },
    headerIconContainer: {
        marginRight: spacing.s,
        width: 32,
        height: 32,
        borderRadius: 16,
        justifyContent: 'center',
        alignItems: 'center',
    },
    headerTitle: {
        fontSize: typography.size.xl,
        fontWeight: typography.weight.bold,
    },
    iconButton: {
        width: 40,
        height: 40,
        borderRadius: spacing.radius.round,
        justifyContent: 'center',
        alignItems: 'center',
    },
    searchContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        marginHorizontal: spacing.l,
        borderRadius: spacing.radius.l,
        paddingHorizontal: spacing.m,
        paddingVertical: 12, // consistent height
        marginBottom: spacing.l,
    },
    searchIcon: {
        marginRight: spacing.s,
    },
    searchInput: {
        flex: 1,
        fontSize: typography.size.m,
        padding: 0,
    },
    listContent: {
        paddingHorizontal: spacing.l,
        paddingBottom: 80,
    },
    sectionHeader: {
        fontSize: typography.size.m,
        fontWeight: typography.weight.bold,
        marginTop: spacing.m,
        marginBottom: spacing.m,
    },
    contactItem: {
        flexDirection: 'row',
        alignItems: 'center',
        paddingVertical: spacing.m,
        borderBottomWidth: 1,
    },
    avatar: {
        width: 50,
        height: 50,
        borderRadius: spacing.radius.round,
        marginRight: spacing.m,
    },
    placeholderAvatar: {
        justifyContent: 'center',
        alignItems: 'center',
    },
    avatarText: {
        color: '#FFFFFF',
        fontSize: typography.size.l,
        fontWeight: typography.weight.bold,
    },
    contactInfo: {
        flex: 1,
    },
    name: {
        fontSize: typography.size.m,
        fontWeight: typography.weight.bold,
        marginBottom: 2,
    },
    detail: {
        fontSize: typography.size.s,
    },
    actionButton: {
        paddingVertical: 8,
        paddingHorizontal: 16,
        borderRadius: spacing.radius.l,
        minWidth: 80,
        alignItems: 'center',
    },
    actionText: {
        fontSize: typography.size.s,
        fontWeight: typography.weight.bold,
    },
    fab: {
        position: 'absolute',
        bottom: spacing.xl,
        right: spacing.xl,
        width: 60,
        height: 60,
        borderRadius: spacing.radius.round,
        justifyContent: 'center',
        alignItems: 'center',
        shadowOffset: { width: 0, height: 4 },
        shadowOpacity: 0.3,
        shadowRadius: 10,
        elevation: 8,
    }
});

export default ContactsScreen;
