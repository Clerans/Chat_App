import React from 'react';
import { View, Text, StyleSheet, ScrollView, TouchableOpacity, Image, Platform } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Key, Lock, MessageSquare, Bell, Globe, HelpCircle, Users, LogOut, ChevronRight, Edit2 } from 'lucide-react-native';
import * as ImagePicker from 'expo-image-picker';
import { useAuth } from '../context/AuthContext';
import { useTheme } from '../context/ThemeContext';
import { spacing, typography } from '../theme';
import { BASE_URL } from '../api/client';

const ProfileItem = ({ icon: Icon, title, onPress, theme, isDanger }) => (
    <TouchableOpacity
        style={styles.itemContainer}
        onPress={onPress}
        activeOpacity={0.7}
    >
        <View style={styles.itemLeft}>
            <View style={[styles.iconWrapper, { backgroundColor: isDanger ? 'rgba(239, 68, 68, 0.1)' : 'rgba(47, 107, 255, 0.1)' }]}>
                <Icon size={20} color={isDanger ? theme.danger : theme.primary} />
            </View>
            <Text style={[styles.itemTitle, { color: theme.text }]}>{title}</Text>
        </View>
        <ChevronRight size={20} color={theme.textSecondary} />
    </TouchableOpacity>
);

const ProfileScreen = ({ navigation }) => {
    const { user, logout, updateProfile } = useAuth();
    const { theme } = useTheme();

    const handleEditPhoto = async () => {
        const permissionResult = await ImagePicker.requestMediaLibraryPermissionsAsync();
        if (permissionResult.granted === false) {
            alert("Permission to access camera roll is required!");
            return;
        }

        const result = await ImagePicker.launchImageLibraryAsync({
            mediaTypes: ImagePicker.MediaTypeOptions.Images,
            allowsEditing: true,
            aspect: [1, 1],
            quality: 0.8,
        });

        if (!result.canceled && result.assets && result.assets.length > 0) {
            const selectedImage = result.assets[0];
            const uri = selectedImage.uri;
            
            const formData = new FormData();
            const uriParts = uri.split('/');
            const filename = uriParts[uriParts.length - 1];
            const fileType = filename.split('.').pop();

            formData.append('profile_image', {
                uri: Platform.OS === 'ios' ? uri.replace('file://', '') : uri,
                name: filename,
                type: `image/${fileType === 'jpg' || fileType === 'jpeg' ? 'jpeg' : 'png'}`,
            });

            await updateProfile(formData);
        }
    };

    const getAvatarUri = () => {
        if (user?.profile_image) {
            return user.profile_image.startsWith('http') ? user.profile_image : `${BASE_URL}${user.profile_image}`;
        }
        return `https://i.pravatar.cc/300?u=${user?.email || 'default'}`;
    };

    return (
        <SafeAreaView style={[styles.container, { backgroundColor: theme.background }]}>
            <ScrollView contentContainerStyle={styles.scrollContent}>
                {/* Header Profile Section */}
                <View style={[styles.profileHeader, { borderBottomColor: theme.border }]}>
                    <Image
                        source={{ uri: getAvatarUri() }}
                        style={styles.avatar}
                    />
                    <View style={styles.profileInfo}>
                        <Text style={[styles.userName, { color: theme.text }]}>{user?.name || 'User'}</Text>
                        <Text style={[styles.userEmail, { color: theme.textSecondary }]}>{user?.email || 'email@example.com'}</Text>
                    </View>
                    <TouchableOpacity style={styles.editButton} onPress={handleEditPhoto}>
                        <Edit2 size={20} color={theme.online} />
                    </TouchableOpacity>
                </View>

                {/* Menu Items */}
                <View style={styles.menuContainer}>
                    <ProfileItem icon={Key} title="Account" onPress={() => { }} theme={theme} />
                    <ProfileItem icon={Lock} title="Privacy" onPress={() => { }} theme={theme} />
                    <ProfileItem icon={MessageSquare} title="Chat" onPress={() => navigation.navigate('Messages')} theme={theme} />
                    <ProfileItem icon={Bell} title="Notification" onPress={() => { }} theme={theme} />
                    <ProfileItem icon={Globe} title="App Language" onPress={() => { }} theme={theme} />
                    <ProfileItem icon={HelpCircle} title="Help" onPress={() => { }} theme={theme} />
                    <ProfileItem icon={Users} title="Invite A Friend" onPress={() => { }} theme={theme} />
                    <ProfileItem icon={LogOut} title="Log Out" onPress={logout} theme={theme} isDanger />
                </View>
            </ScrollView>
        </SafeAreaView>
    );
};

const styles = StyleSheet.create({
    container: {
        flex: 1,
    },
    scrollContent: {
        paddingBottom: 40,
    },
    profileHeader: {
        flexDirection: 'row',
        alignItems: 'center',
        padding: spacing.xl,
        borderBottomWidth: 1,
        marginBottom: spacing.m,
    },
    avatar: {
        width: 60,
        height: 60,
        borderRadius: 30,
    },
    profileInfo: {
        flex: 1,
        marginLeft: spacing.m,
    },
    userName: {
        fontSize: typography.size.l,
        fontWeight: typography.weight.bold,
        marginBottom: 4,
    },
    userEmail: {
        fontSize: typography.size.s,
    },
    editButton: {
        padding: spacing.s,
    },
    menuContainer: {
        paddingHorizontal: spacing.l,
    },
    itemContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'space-between',
        paddingVertical: spacing.l,
    },
    itemLeft: {
        flexDirection: 'row',
        alignItems: 'center',
    },
    iconWrapper: {
        width: 40,
        height: 40,
        borderRadius: 20,
        justifyContent: 'center',
        alignItems: 'center',
        marginRight: spacing.m,
    },
    itemTitle: {
        fontSize: typography.size.m,
        fontWeight: typography.weight.medium,
    },
});

export default ProfileScreen;
