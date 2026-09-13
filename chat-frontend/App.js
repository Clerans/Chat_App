import React, { useEffect } from 'react';
import { StatusBar } from 'expo-status-bar';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Platform } from 'react-native';
import * as NavigationBar from 'expo-navigation-bar';
import { AuthProvider } from './src/context/AuthContext';
import { ChatProvider } from './src/context/ChatContext';
import { ThemeProvider } from './src/context/ThemeContext';
import AppNavigator from './src/navigation';

export default function App() {
  useEffect(() => {
    if (Platform.OS === 'android') {
      NavigationBar.setBackgroundColorAsync('#0B141F');
      NavigationBar.setButtonStyleAsync('light');
    }
  }, []);

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: '#0B141F' }}>
      <ThemeProvider>
        <AuthProvider>
          <ChatProvider>
            <AppNavigator />
            <StatusBar barStyle="light-content" backgroundColor="#0B141F" />
          </ChatProvider>
        </AuthProvider>
      </ThemeProvider>
    </SafeAreaView>
  );
}
