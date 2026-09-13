import React, { createContext, useState, useEffect, useContext } from 'react';
import { client } from '../api/client';
import { setItem, getItem, deleteItem } from '../utils/storage';

const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
    const [user, setUser] = useState(null);
    const [isLoading, setIsLoading] = useState(true);

    useEffect(() => {
        const bootstrapAsync = async () => {
            try {
                const userToken = await getItem('userToken');
                const userData = await getItem('userData');

                if (userToken && userData) {
                    client.defaults.headers.common['Authorization'] = userToken;
                    setUser(JSON.parse(userData));
                }
            } catch (e) {
                console.error('Restoring token failed', e);
            }
            setIsLoading(false);
        };

        bootstrapAsync();
    }, []);

    const login = async (email, password) => {
        try {
            const res = await client.post('/auth/login', { email, password });
            const { token, user } = res.data;

            setUser(user);
            await setItem('userToken', token);
            await setItem('userData', JSON.stringify(user));

            client.defaults.headers.common['Authorization'] = token;
            return true;
        } catch (error) {
            console.error('Login failed:', error.response?.data || error.message);
            return false;
        }
    };

    const register = async (email, password, name) => {
        try {
            const res = await client.post('/auth/register', { email, password, name });
            const { token, user } = res.data;

            setUser(user);
            await setItem('userToken', token);
            await setItem('userData', JSON.stringify(user));

            client.defaults.headers.common['Authorization'] = token;
            return true;
        } catch (error) {
            console.error('Registration failed:', error.response?.data || error.message);
            return false;
        }
    };

    const logout = async () => {
        setUser(null);
        await deleteItem('userToken');
        await deleteItem('userData');
        delete client.defaults.headers.common['Authorization'];
    };

    const updateProfile = async (formData) => {
        try {
            const res = await client.put('/auth/profile', formData, {
                headers: {
                    'Content-Type': 'multipart/form-data',
                },
            });
            const updatedUser = res.data;
            setUser(updatedUser);
            await setItem('userData', JSON.stringify(updatedUser));
            return true;
        } catch (error) {
            console.error('Update profile failed:', error.response?.data || error.message);
            return false;
        }
    };

    return (
        <AuthContext.Provider value={{ user, isLoading, login, register, logout, updateProfile }}>
            {children}
        </AuthContext.Provider>
    );
};

export const useAuth = () => useContext(AuthContext);
