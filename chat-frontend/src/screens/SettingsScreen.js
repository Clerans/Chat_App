import React from 'react';
import { View, Text, StyleSheet, TouchableOpacity, Switch } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { User, Bell, Lock, HelpCircle, LogOut, ChevronRight } from 'lucide-react-native';
import { useAuth } from '../context/AuthContext';
import { useTheme } from '../context/ThemeContext';
import { spacing, typography, shadows } from '../theme';

const SettingsItem = ({ icon: Icon, title, value, isSwitch, onPress, theme, isSwitchedOn }) => (
    <TouchableOpacity style={[styles.item, { borderBottomColor: theme.border }]} onPress={onPress} disabled={isSwitch}>
        <View style={styles.itemLeft}>
            <View style={[styles.iconContainer, { backgroundColor: theme.surface }]}>
                <Icon size={20} color={theme.textSecondary} />
            </View>
            <Text style={[styles.itemTitle, { color: theme.text }]}>{title}</Text>
        </View>
        {isSwitch ? (
            <Switch
                value={isSwitchedOn}
                onValueChange={onPress}
                trackColor={{ false: theme.border, true: theme.primary }}
                thumbColor={isSwitchedOn ? '#FFFFFF' : '#f4f3f4'}
            />
        ) : (
            <ChevronRight size={20} color={theme.textSecondary} />
        )}
    </TouchableOpacity>
);

const SettingsScreen = ({ navigation }) => {
    const { logout } = useAuth();
    const { theme } = useTheme();
    const [notifications, setNotifications] = React.useState(true);

    return (
        <SafeAreaView style={[styles.container, { backgroundColor: theme.background }]}>
            <View style={styles.header}>
                <Text style={[styles.headerTitle, { color: theme.text }]}>Settings</Text>
            </View>

            <View style={[styles.section, { backgroundColor: theme.surface }]}>
                <SettingsItem
                    icon={User}
                    title="Account"
                    onPress={() => { }}
                    theme={theme}
                />
                <SettingsItem
                    icon={Bell}
                    title="Notifications"
                    isSwitch
                    isSwitchedOn={notifications}
                    onPress={() => setNotifications(!notifications)}
                    theme={theme}
                />
                <SettingsItem
                    icon={Lock}
                    title="Privacy"
                    onPress={() => { }}
                    theme={theme}
                />
            </View>

            <View style={[styles.section, { backgroundColor: theme.surface }]}>
                <SettingsItem
                    icon={HelpCircle}
                    title="Help"
                    onPress={() => { }}
                    theme={theme}
                />
                <SettingsItem
                    icon={LogOut}
                    title="Logout"
                    onPress={logout}
                    theme={theme}
                />
            </View>
        </SafeAreaView>
    );
};

const styles = StyleSheet.create({
    container: {
        flex: 1,
    },
    header: {
        padding: spacing.l,
        paddingBottom: spacing.s,
    },
    headerTitle: {
        fontSize: typography.size.xxl,
        fontWeight: typography.weight.bold,
    },
    section: {
        marginTop: spacing.l,
        marginHorizontal: spacing.l,
        borderRadius: spacing.radius.l,
        overflow: 'hidden',
    },
    item: {
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'space-between',
        padding: spacing.m,
        borderBottomWidth: 1,
    },
    itemLeft: {
        flexDirection: 'row',
        alignItems: 'center',
    },
    iconContainer: {
        width: 32,
        height: 32,
        borderRadius: spacing.radius.s,
        alignItems: 'center',
        justifyContent: 'center',
        marginRight: spacing.m,
    },
    itemTitle: {
        fontSize: typography.size.m,
    },
});

export default SettingsScreen;
