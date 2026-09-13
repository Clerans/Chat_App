import React from 'react';
import { View, Text, StyleSheet } from 'react-native';

const ChatBubble = ({ text, time, isMyMessage, status, theme }) => {
    const containerStyle = isMyMessage
        ? { ...styles.myMessage, backgroundColor: theme.bubbleSent }
        : { ...styles.theirMessage, backgroundColor: theme.bubbleReceived, borderColor: theme.border };

    const textStyle = isMyMessage
        ? { ...styles.myMessageText, color: theme.text } // Assuming sent bubble text color logic
        : { ...styles.theirMessageText, color: theme.text };

    const timeStyle = { ...styles.timeText, color: theme.textSecondary };

    return (
        <View style={[styles.container, containerStyle]}>
            <Text style={textStyle}>{text}</Text>
            <View style={styles.footer}>
                <Text style={timeStyle}>{time}</Text>
                {isMyMessage && (
                    <Text style={styles.status}>{status === 'read' ? '✓✓' : '✓'}</Text>
                )}
            </View>
        </View>
    );
};

const styles = StyleSheet.create({
    container: {
        maxWidth: '80%',
        padding: 10,
        borderRadius: 12,
        marginVertical: 4,
    },
    myMessage: {
        alignSelf: 'flex-end',
        borderTopRightRadius: 2,
    },
    theirMessage: {
        alignSelf: 'flex-start',
        borderTopLeftRadius: 2,
        borderWidth: 1,
    },
    myMessageText: {
        fontSize: 16,
    },
    theirMessageText: {
        fontSize: 16,
    },
    footer: {
        flexDirection: 'row',
        justifyContent: 'flex-end',
        alignItems: 'center',
        marginTop: 4,
    },
    timeText: {
        fontSize: 10,
        marginRight: 4,
    },
    status: {
        fontSize: 12,
        color: '#34B7F1', // Blue ticks
    }
});

export default ChatBubble;
