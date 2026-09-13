import React, { createContext, useState, useContext, useEffect, useCallback } from 'react';
import { client, socket, BASE_URL } from '../api/client';
import { useAuth } from './AuthContext';

const ChatContext = createContext();

export const ChatProvider = ({ children }) => {
    const [chats, setChats] = useState([]);
    const { user } = useAuth();

    // Connect socket when user is logged in
    useEffect(() => {
        if (user) {
            socket.auth = { userId: user.id }; // Optional: send user ID if needed by server middleware
            socket.connect();

            socket.on('connect', () => {
                console.log('Socket Connected:', socket.id);
            });

            socket.on('receive_message', (message) => {
                console.log('New Message Received:', message);
                const isMe = message.sender_id === user.id || message.senderId === user.id;

                setChats(prevChats => {
                    return prevChats.map(chat => {
                        if (chat.id === message.chatId || chat.id === message.chat_id) {
                            // Check if message already exists (optimistic update case)
                            if (chat.messages.some(m => m.id === message.id)) {
                                return chat;
                            }
                            return {
                                ...chat,
                                message: message.content, // Update last message text for HomeScreen
                                time: new Date(message.created_at).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }), // Update time
                                unread: isMe ? chat.unread : (chat.unread + 1), // Increment unread count if received from other user
                                messages: [...chat.messages, formatMessage(message)],
                            };
                        }
                        return chat;
                    });
                });
            });

            socket.on('typing', (chatId) => {
                setChats(prevChats => {
                    return prevChats.map(chat => {
                        if (chat.id === chatId) {
                            return { ...chat, isTyping: true };
                        }
                        return chat;
                    });
                });
            });

            socket.on('stop_typing', (chatId) => {
                setChats(prevChats => {
                    return prevChats.map(chat => {
                        if (chat.id === chatId) {
                            return { ...chat, isTyping: false };
                        }
                        return chat;
                    });
                });
            });

            return () => {
                socket.off('connect');
                socket.off('receive_message');
                socket.off('typing');
                socket.off('stop_typing');
                socket.disconnect();
            };
        }
    }, [user]);

    // Fetch Chats
    const fetchChats = useCallback(async () => {
        if (!user) return;
        try {
            const res = await client.get('/chats');
            setChats(res.data.map(chat => ({
                ...formatChat(chat),
                messages: [] // Initialize messages as empty, fetch later
            })));
        } catch (err) {
            console.error('Fetch chats failed', err);
        }
    }, [user]);

    const fetchMessages = async (chatId) => {
        try {
            const res = await client.get(`/messages/${chatId}`);
            const newMessages = res.data.map(formatMessage);

            setChats(prev => prev.map(chat => {
                if (chat.id === chatId) {
                    return {
                        ...chat,
                        messages: newMessages
                    };
                }
                return chat;
            }));
        } catch (err) {
            console.error('Fetch messages failed', err);
        }
    };

    useEffect(() => {
        fetchChats();
    }, [fetchChats]);

    const sendMessage = async (chatId, text, senderId) => {
        try {
            // 1. Save to DB
            const res = await client.post('/messages', {
                chatId,
                content: text,
                messageType: 'text'
            });

            const savedMessage = res.data;

            // 2. Emit to Socket
            socket.emit('send_message', {
                ...savedMessage,
                chatId // ensure chatId is present for room broadcasting
            });

            // Optimistic update (optional, but good for UX)
            // For now relying on socket 'receive_message' to update UI to avoid complexity
        } catch (err) {
            console.error('Send message failed', err);
        }
    };

    const sendFileMessage = async (formData) => {
        try {
            const res = await client.post('/messages', formData, {
                headers: {
                    'Content-Type': 'multipart/form-data',
                },
            });
            const savedMessage = res.data;

            // Emit to socket
            socket.emit('send_message', {
                ...savedMessage,
                chatId: savedMessage.chat_id || savedMessage.chatId,
            });
            return savedMessage;
        } catch (err) {
            console.error('Send file message failed', err);
            return null;
        }
    };

    const markAsRead = async (chatId) => {
        try {
            await client.put(`/messages/read/${chatId}`);
            setChats(prevChats => {
                return prevChats.map(chat => {
                    if (chat.id === chatId) {
                        return { ...chat, unread: 0 };
                    }
                    return chat;
                });
            });
        } catch (err) {
            console.error('Mark as read failed', err);
        }
    };

    const createChat = async (userId) => {
        try {
            const res = await client.post('/chats', { userId });
            const newChat = formatChat(res.data);
            setChats(prev => {
                if (prev.find(c => c.id === newChat.id)) return prev;
                return [newChat, ...prev];
            });
            return newChat;
        } catch (err) {
            console.error('Create chat failed', err);
            return null;
        }
    };

    return (
        <ChatContext.Provider value={{ chats, sendMessage, sendFileMessage, markAsRead, fetchChats, createChat, fetchMessages }}>
            {children}
        </ChatContext.Provider>
    );
};

// Helper to format backend message to frontend structure if needed
const formatMessage = (msg) => ({
    id: msg.id,
    text: msg.content,
    senderId: msg.sender_id,
    timestamp: msg.created_at,
    messageType: msg.message_type || 'text',
    fileUrl: msg.file_url ? (msg.file_url.startsWith('http') ? msg.file_url : `${BASE_URL}${msg.file_url}`) : null,
});

const formatChat = (chat) => {
    // Determine chat name (other user's name)
    const otherUser = chat.other_users && chat.other_users.length > 0 ? chat.other_users[0] : { name: 'Chat' };

    const getAvatarUri = () => {
        if (otherUser.profile_image) {
            return otherUser.profile_image.startsWith('http') ? otherUser.profile_image : `${BASE_URL}${otherUser.profile_image}`;
        }
        return `https://i.pravatar.cc/150?u=${otherUser.id}`;
    };

    return {
        id: chat.id,
        name: otherUser.name,
        otherUser: {
            ...otherUser,
            avatar: getAvatarUri()
        },
        message: chat.last_message || 'No messages yet',
        time: chat.last_message_time ? new Date(chat.last_message_time).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) : '',
        unread: chat.unread_count || 0,
        avatar: getAvatarUri(),
        messages: chat.messages ? chat.messages.map(formatMessage) : [],
    };
};

export const useChat = () => useContext(ChatContext);
