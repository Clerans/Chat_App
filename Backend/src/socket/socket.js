module.exports = (io) => {
    io.on('connection', (socket) => {
        console.log('User Connected', socket.id);

        socket.on('join_chat', (chatId) => {
            socket.join(chatId);
            console.log(`User ${socket.id} joined chat ${chatId}`);
        });

        socket.on('send_message', (data) => {
            // Broadcast to everyone in the room INCLUDING sender (upto frontend to handle duplication if any, usually valid to just append)
            // Or broadcast.to(chatId) to exclude sender. User asked "broadcast to room". keeping it simple.
            io.to(data.chatId).emit('receive_message', data);
        });

        socket.on('typing', (chatId) => {
            socket.broadcast.to(chatId).emit('typing', chatId);
        });

        socket.on('stop_typing', (chatId) => {
            socket.broadcast.to(chatId).emit('stop_typing', chatId);
        });

        socket.on('disconnect', () => {
            console.log('User Disconnected', socket.id);
        });
    });
};
