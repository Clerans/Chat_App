import React from 'react';
import { View, Image, StyleSheet } from 'react-native';
import { colors } from '../theme/colors';

const Avatar = ({ uri, size = 50, status = 'offline' }) => {
    const isOnline = status === 'Online' || status === 'online';

    return (
        <View style={[styles.container, { width: size, height: size }]}>
            <Image source={{ uri }} style={[styles.image, { width: size, height: size, borderRadius: size / 2 }]} />
            {isOnline && <View style={styles.statusIndicator} />}
        </View>
    );
};

const styles = StyleSheet.create({
    container: {
        position: 'relative',
    },
    image: {
        backgroundColor: '#ccc',
    },
    statusIndicator: {
        position: 'absolute',
        bottom: 0,
        right: 0,
        width: 14,
        height: 14,
        borderRadius: 7,
        backgroundColor: colors.light.online,
        borderWidth: 2,
        borderColor: '#fff',
    },
});

export default Avatar;
