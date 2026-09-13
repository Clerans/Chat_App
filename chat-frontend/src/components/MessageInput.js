import React, { useState } from 'react';
import { View, TextInput, TouchableOpacity, StyleSheet } from 'react-native';
import { Send, Plus, Mic } from 'lucide-react-native';

const MessageInput = ({ onSend, theme }) => {
    const [text, setText] = useState('');

    const handleSend = () => {
        if (text.trim()) {
            onSend(text.trim());
            setText('');
        }
    };

    return (
        <View style={[styles.container, { backgroundColor: theme.background }]}>
            <TouchableOpacity style={styles.attachButton}>
                <Plus size={24} color={theme.textSecondary} />
            </TouchableOpacity>

            <TextInput
                style={[styles.input, {
                    backgroundColor: theme.inputBackground,
                    color: theme.text,
                    borderColor: theme.border
                }]}
                value={text}
                onChangeText={setText}
                placeholder="Message"
                placeholderTextColor={theme.textSecondary}
                multiline
            />

            <TouchableOpacity
                style={[styles.sendButton, { backgroundColor: theme.primary }]}
                onPress={text.trim() ? handleSend : () => { }}
            >
                {text.trim() ? (
                    <Send size={20} color="#fff" />
                ) : (
                    <Mic size={20} color="#fff" />
                )}
            </TouchableOpacity>
        </View>
    );
};

const styles = StyleSheet.create({
    container: {
        flexDirection: 'row',
        alignItems: 'flex-end',
        padding: 8,
    },
    attachButton: {
        padding: 10,
        justifyContent: 'center',
        alignItems: 'center',
    },
    input: {
        flex: 1,
        borderRadius: 20,
        paddingHorizontal: 16,
        paddingTop: 10,
        paddingBottom: 10,
        marginHorizontal: 8,
        maxHeight: 100,
        fontSize: 16,
        borderWidth: 1,
    },
    sendButton: {
        width: 44,
        height: 44,
        borderRadius: 22,
        justifyContent: 'center',
        alignItems: 'center',
        marginBottom: 0,
    },
});

export default MessageInput;
