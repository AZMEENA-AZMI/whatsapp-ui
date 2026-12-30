import  'chat.dart';
import 'message.dart';

final List<Chat> chats = List.generate(20, (i) {
  const names = [
    'Rahul', 'Priya', 'Family Group', 'Arjun', 'Neha',
    'Amit', 'Sneha', 'Office Team', 'Vikram', 'Pooja',
    'Karan', 'Divya', 'College Friends', 'Rohan', 'Anjali',
    'Mohit', 'Kavya', 'Sanjay', 'Isha', 'Dad',
  ];
  const msgs = [
    'Are we meeting today?', 'Sent you the notes', 'Mom: Dinner at 8',
    'Haha that was funny', 'Call me when free', 'Ok done',
    'See you tomorrow', 'Meeting at 3 PM', 'Thanks bro', 'Happy birthday!',
    'Where are you?', 'Send the photos', 'Trip plan is ready',
    'Good morning', 'Check your email', 'Lets go for lunch',
    'Wow nice', 'Call me back', 'Reached home', 'Take care',
  ];
  const days = ['Monday', 'Sunday', 'Saturday', 'Friday', '12/11/2026'];

  return Chat(
    name: names[i],
    lastMessage: msgs[i],
    time: i < 4
        ? '${11 - i}:15 AM'
        : i < 8
            ? 'Yesterday'
            : days[i % 5],
    avatarUrl: '',
    unreadCount: i % 3 == 0 ? (i % 5) + 1 : 0,
  );
});

const List<Message> messages = [
  Message(text: 'Hey! How are you?', time: '10:30 AM', isSentByMe: false),
  Message(text: 'I am good, you?', time: '10:31 AM', isSentByMe: true),
  Message(text: 'Doing great. Are we meeting today?', time: '10:45 AM', isSentByMe: false),
  Message(text: 'Yes, around 5 PM', time: '10:46 AM', isSentByMe: true),
];