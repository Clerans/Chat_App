import React, { useState, useEffect, useRef } from 'react';
import { View, Text, StyleSheet, FlatList, TextInput, TouchableOpacity, KeyboardAvoidingView, Platform, Image } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { ArrowLeft, MoreVertical, Paperclip, Send, Smile, Phone, Video, Camera, Mic, CheckCheck } from 'lucide-react-native';
import * as ImagePicker from 'expo-image-picker';
import { useChat } from '../context/ChatContext';
import { useAuth } from '../context/AuthContext';
import { useTheme } from '../context/ThemeContext';
import { socket } from '../api/client';
import { spacing, typography, shadows } from '../theme';

const MessageBubble = ({ item, currentUserId, theme }) => {
    const isMe = item.senderId === currentUserId;
    const isImage = item.messageType === 'image' && item.fileUrl;

    return (
        <View style={[
            styles.bubbleContainer,
            isMe ? styles.myBubbleContainer : styles.otherBubbleContainer
        ]}>
            <View style={[
                styles.bubble,
                isMe ?
                    { backgroundColor: theme.primary, borderBottomRightRadius: 0 } : // Squared off corner for sender
                    { backgroundColor: theme.surface, borderBottomLeftRadius: 0 },    // Squared off corner for receiver
                isImage && { padding: 4, borderRadius: spacing.radius.l }
            ]}>
                <View style={styles.bubbleContent}>
                    {isImage ? (
                        <Image 
                            source={{ uri: item.fileUrl }} 
                            style={{ 
                                width: 220, 
                                height: 220, 
                                borderRadius: spacing.radius.m, 
                                marginBottom: 4 
                            }} 
                            resizeMode="cover"
                        />
                    ) : (
                        <Text style={[
                            styles.messageText,
                            { color: isMe ? '#FFFFFF' : theme.text }
                        ]}>
                            {item.text}
                            <Text style={{ color: 'transparent', fontSize: 10 }}>{"\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0"}</Text>
                        </Text>
                    )}
                    <View style={[styles.metaContainer, isImage && { position: 'relative', alignSelf: 'flex-end', paddingRight: 4, paddingBottom: 2 }]}>
                        <Text style={[
                            styles.timeText,
                            { color: isMe ? 'rgba(255,255,255,0.7)' : theme.textSecondary }
                        ]}>
                            {new Date(item.timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', hour12: true }).toLowerCase()}
                        </Text>
                        {isMe && (
                            <CheckCheck size={16} color="#34B7F1" style={{ marginLeft: 4 }} />
                        )}
                    </View>
                </View>
            </View>
        </View>
    );
};

const ChatScreen = ({ navigation, route }) => {
    const { chatId, user } = route.params || { user: { name: 'Chat', avatar: 'https://i.pravatar.cc/300?u=default' } };
    const [message, setMessage] = useState('');
    const { chats, sendMessage, fetchMessages, sendFileMessage, markAsRead } = useChat();
    const { user: currentUser } = useAuth();
    const { theme } = useTheme();
    const flatListRef = useRef(null);
    const typingTimeoutRef = useRef(null);
    const [isRecipientTyping, setIsRecipientTyping] = useState(false);

    const handlePickImage = async () => {
        const permissionResult = await ImagePicker.requestMediaLibraryPermissionsAsync();
        if (permissionResult.granted === false) {
            alert("Permission to access camera roll is required!");
            return;
        }

        const result = await ImagePicker.launchImageLibraryAsync({
            mediaTypes: ImagePicker.MediaTypeOptions.Images,
            allowsEditing: true,
            quality: 0.8,
        });

        if (!result.canceled && result.assets && result.assets.length > 0) {
            await uploadImageMessage(result.assets[0].uri);
        }
    };

    const handleTakeImage = async () => {
        const permissionResult = await ImagePicker.requestCameraPermissionsAsync();
        if (permissionResult.granted === false) {
            alert("Permission to access camera is required!");
            return;
        }

        const result = await ImagePicker.launchCameraAsync({
            allowsEditing: true,
            quality: 0.8,
        });

        if (!result.canceled && result.assets && result.assets.length > 0) {
            await uploadImageMessage(result.assets[0].uri);
        }
    };

    const uploadImageMessage = async (uri) => {
        const formData = new FormData();
        const uriParts = uri.split('/');
        const filename = uriParts[uriParts.length - 1];
        const fileType = filename.split('.').pop();

        formData.append('chatId', chatId);
        formData.append('messageType', 'image');
        formData.append('file', {
            uri: Platform.OS === 'ios' ? uri.replace('file://', '') : uri,
            name: filename,
            type: `image/${fileType === 'jpg' || fileType === 'jpeg' ? 'jpeg' : 'png'}`,
        });

        await sendFileMessage(formData);
    };

    // Find current chat data from context
    const currentChat = chats.find(c => c.id === chatId);
    useEffect(() => {
        if (chatId) {
            fetchMessages(chatId);
            markAsRead(chatId);
            socket.emit('join_chat', chatId);

            socket.on('typing', (incomingChatId) => {
                if (incomingChatId === chatId) {
                    setIsRecipientTyping(true);
                }
            });

            socket.on('stop_typing', (incomingChatId) => {
                if (incomingChatId === chatId) {
                    setIsRecipientTyping(false);
                }
            });

            return () => {
                socket.off('typing');
                socket.off('stop_typing');
            };
        }
    }, [chatId]);

    const { messages } = currentChat || { messages: [] };

    const handleSend = () => {
        if (message.trim()) {
            sendMessage(chatId, message, currentUser.id);
            setMessage('');
            if (typingTimeoutRef.current) {
                clearTimeout(typingTimeoutRef.current);
            }
            socket.emit('stop_typing', chatId);
        }
    };

    const handleTextChange = (text) => {
        setMessage(text);
        if (chatId) {
            socket.emit('typing', chatId);
            if (typingTimeoutRef.current) {
                clearTimeout(typingTimeoutRef.current);
            }
            typingTimeoutRef.current = setTimeout(() => {
                socket.emit('stop_typing', chatId);
            }, 1500);
        }
    };

    return (
        <SafeAreaView style={[styles.container, { backgroundColor: theme.background }]} edges={['top', 'left', 'right']}>
            {/* Header */}
            <View style={[styles.header, { borderBottomColor: theme.border }]}>
                <View style={styles.headerLeft}>
                    <TouchableOpacity onPress={() => navigation.goBack()} style={styles.backButton}>
                        <ArrowLeft size={24} color={theme.text} />
                    </TouchableOpacity>
                    <Image source={{ uri: user.avatar }} style={styles.headerAvatar} />
                    <View style={styles.headerInfo}>
                        <Text style={[styles.headerName, { color: theme.text }]}>{user.name}</Text>
                        <Text style={[styles.headerStatus, { color: theme.online }]}>
                            {isRecipientTyping ? 'typing...' : 'Online'}
                        </Text>
                    </View>
                </View>
                <View style={styles.headerRight}>
                    <TouchableOpacity
                        style={styles.headerIcon}
                        onPress={() => navigation.navigate('Call', { name: user.name, avatar: user.avatar, type: 'video' })}
                    >
                        <Video size={24} color={theme.text} />
                    </TouchableOpacity>
                    <TouchableOpacity
                        style={styles.headerIcon}
                        onPress={() => navigation.navigate('Call', { name: user.name, avatar: user.avatar, type: 'audio' })}
                    >
                        <Phone size={24} color={theme.text} />
                    </TouchableOpacity>
                    <TouchableOpacity style={styles.headerIcon}>
                        <MoreVertical size={24} color={theme.text} />
                    </TouchableOpacity>
                </View>
            </View>

            {/* Content */}
            <View style={styles.contentContainer}>
                {/* Static Background Pattern could go here if using ImageBackground */}

                <FlatList
                    data={messages}
                    keyExtractor={(item, index) => item.id ? item.id.toString() : index.toString()}
                    renderItem={({ item }) => <MessageBubble item={item} currentUserId={currentUser?.id} theme={theme} />}
                    contentContainerStyle={styles.listContent}
                    onContentSizeChange={() => flatListRef.current?.scrollToEnd({ animated: true })}
                    ref={flatListRef}
                    ListHeaderComponent={() => (
                        <View style={styles.dateSeparator}>
                            <View style={styles.line} />
                            <Text style={[styles.dateText, { color: theme.textSecondary }]}>Today</Text>
                            <View style={styles.line} />
                        </View>
                    )}
                />
            </View>

            {/* Input Area */}
            <KeyboardAvoidingView
                behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
                keyboardVerticalOffset={Platform.OS === 'ios' ? 90 : 0}
            >
                <View style={[styles.inputContainer, { backgroundColor: theme.background }]}>
                    <View style={[styles.inputWrapper, { backgroundColor: theme.surface }]}>
                        <TouchableOpacity style={styles.iconButton}>
                            <Smile size={24} color={theme.textSecondary} />
                        </TouchableOpacity>

                        <TextInput
                            style={[styles.input, { color: theme.text }]}
                            placeholder="Message"
                            placeholderTextColor={theme.textSecondary}
                            value={message}
                            onChangeText={handleTextChange}
                            multiline
                        />

                        <View style={styles.inputRightIcons}>
                            <TouchableOpacity style={styles.iconButton} onPress={handlePickImage}>
                                <Paperclip size={22} color={theme.textSecondary} />
                            </TouchableOpacity>
                            <TouchableOpacity style={styles.iconButton} onPress={handleTakeImage}>
                                <Camera size={22} color={theme.textSecondary} />
                            </TouchableOpacity>
                        </View>
                    </View>

                    <TouchableOpacity
                        style={[
                            styles.sendButton,
                            {
                                backgroundColor: theme.primary, // Blue theme
                                shadowColor: theme.primary,
                            }
                        ]}
                        onPress={handleSend}
                    >
                        {message.trim() ? (
                            <Send size={20} color="#FFFFFF" style={{ marginLeft: 2 }} />
                        ) : (
                            <Mic size={20} color="#FFFFFF" />
                        )}
                    </TouchableOpacity>
                </View>
            </KeyboardAvoidingView>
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
        paddingHorizontal: spacing.m,
        paddingVertical: spacing.s,
        borderBottomWidth: 0, // Clean header
        elevation: 0,
    },
    headerLeft: {
        flexDirection: 'row',
        alignItems: 'center',
        flex: 1,
    },
    backButton: {
        marginRight: spacing.s,
    },
    headerAvatar: {
        width: 40,
        height: 40,
        borderRadius: 20,
        marginRight: spacing.m,
    },
    headerInfo: {
        justifyContent: 'center',
    },
    headerName: {
        fontSize: typography.size.m,
        fontWeight: typography.weight.bold,
    },
    headerStatus: {
        fontSize: typography.size.xs,
        fontWeight: typography.weight.medium,
    },
    headerRight: {
        flexDirection: 'row',
        alignItems: 'center',
    },
    headerIcon: {
        marginLeft: spacing.l,
    },
    contentContainer: {
        flex: 1,
        backgroundColor: 'rgba(0,0,0,0)', // Transparent for now, allows theme background
    },
    dateSeparator: {
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'center',
        marginVertical: spacing.l,
    },
    line: {
        flex: 1,
        height: 1,
        backgroundColor: 'rgba(128,128,128, 0.2)',
        marginHorizontal: spacing.m,
    },
    dateText: {
        fontSize: typography.size.xs,
        fontWeight: typography.weight.medium,
        textTransform: 'uppercase',
        letterSpacing: 1,
    },
    listContent: {
        paddingHorizontal: spacing.l,
        paddingBottom: spacing.l,
    },
    bubbleContainer: {
        marginBottom: spacing.m,
        maxWidth: '80%', // Slightly wider
    },
    myBubbleContainer: {
        alignSelf: 'flex-end',
    },
    otherBubbleContainer: {
        alignSelf: 'flex-start',
    },
    bubble: {
        borderRadius: spacing.radius.l, // More rounded
        paddingHorizontal: spacing.l,
        paddingTop: spacing.s, // Less vertical padding for tighter look
        paddingBottom: 6, // Specific bottom padding for time alignment
        minWidth: 80,
    },
    bubbleContent: {
        flexDirection: 'column',
    },
    messageText: {
        fontSize: typography.size.m,
        lineHeight: 22,
    },
    metaContainer: {
        position: 'absolute',
        bottom: 0,
        right: 0,
        flexDirection: 'row',
        alignItems: 'center',
    },
    timeText: {
        fontSize: 10,
    },
    inputContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        padding: spacing.m,
        paddingBottom: Platform.OS === 'ios' ? 0 : spacing.m,
    },
    inputWrapper: {
        flex: 1,
        flexDirection: 'row',
        alignItems: 'center',
        borderRadius: 25,
        paddingHorizontal: spacing.s, // reduced padding since icon is there
        marginRight: spacing.m, // Space for the mic button
        height: 50,
    },
    input: {
        flex: 1,
        fontSize: typography.size.m,
        maxHeight: 100,
        paddingHorizontal: spacing.s,
    },
    inputRightIcons: {
        flexDirection: 'row',
        alignItems: 'center',
    },
    iconButton: {
        padding: spacing.s,
    },
    sendButton: {
        width: 50,
        height: 50,
        borderRadius: 25,
        justifyContent: 'center',
        alignItems: 'center',
        shadowOffset: { width: 0, height: 4 },
        shadowOpacity: 0.3,
        shadowRadius: 8,
        elevation: 5,
    }
});

export default ChatScreen;
