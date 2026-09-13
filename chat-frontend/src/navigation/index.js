import React from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createStackNavigator } from '@react-navigation/stack';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import { MessageSquare, Phone, Users, Settings, User } from 'lucide-react-native';
import { useAuth } from '../context/AuthContext';

import LoginScreen from '../screens/LoginScreen';
import RegisterScreen from '../screens/RegisterScreen';
import OTPScreen from '../screens/OTPScreen';
import HomeScreen from '../screens/HomeScreen';
import ChatScreen from '../screens/ChatScreen';
import CallsScreen from '../screens/CallsScreen';
import CallScreen from '../screens/CallScreen';
import ContactsScreen from '../screens/ContactsScreen';
import ProfileScreen from '../screens/ProfileScreen';
import SplashScreen from '../screens/SplashScreen';

const Stack = createStackNavigator();
const Tab = createBottomTabNavigator();

const AuthStack = () => (
    <Stack.Navigator screenOptions={{ headerShown: false }}>
        <Stack.Screen name="Login" component={LoginScreen} />
        <Stack.Screen name="Register" component={RegisterScreen} />
        <Stack.Screen name="OTP" component={OTPScreen} />
    </Stack.Navigator>
);

const AppTabs = () => (
    <Tab.Navigator
        screenOptions={{
            headerShown: false,
            tabBarStyle: {
                backgroundColor: '#0B141F',
                borderTopWidth: 0,
                elevation: 0,
                height: 60,
                paddingBottom: 10,
            },
            tabBarActiveTintColor: '#1F8EF1',
            tabBarInactiveTintColor: '#94A3B8',
            tabBarShowLabel: false,
        }}
    >
        <Tab.Screen
            name="Messages"
            component={HomeScreen}
            options={{
                tabBarIcon: ({ color, size }) => <MessageSquare color={color} size={24} />
            }}
        />
        <Tab.Screen
            name="Calls"
            component={CallsScreen}
            options={{
                tabBarIcon: ({ color, size }) => <Phone color={color} size={24} />
            }}
        />
        <Tab.Screen
            name="Contacts"
            component={ContactsScreen}
            options={{
                tabBarIcon: ({ color, size }) => <Users color={color} size={24} />
            }}
        />
        <Tab.Screen
            name="Profile"
            component={ProfileScreen}
            options={{
                tabBarIcon: ({ color, size }) => <User color={color} size={24} />
            }}
        />
    </Tab.Navigator>
);

const AppStack = () => (
    <Stack.Navigator screenOptions={{ headerShown: false }}>
        <Stack.Screen name="Main" component={AppTabs} />
        <Stack.Screen name="Chat" component={ChatScreen} />
        <Stack.Screen name="Call" component={CallScreen} />
    </Stack.Navigator>
);

const AppNavigator = () => {
    const { user, isLoading } = useAuth();

    if (isLoading) {
        return <SplashScreen />;
    }

    return (
        <NavigationContainer>
            {user ? <AppStack /> : <AuthStack />}
        </NavigationContainer>
    );
};

export default AppNavigator;
