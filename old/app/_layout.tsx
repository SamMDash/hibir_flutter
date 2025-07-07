import { Tabs } from 'expo-router';
import React from 'react';
import { MaterialCommunityIcons, Fontisto } from '@expo/vector-icons';
import { StatusBar } from 'expo-status-bar';
import { HapticTab } from '@/components/HapticTab';
import { Colors } from '@/constants/Colors';  // Assuming light colors

// Static tab data
const tabsData = [
  { name: '(1ObGyn)', icon: 'baby-carriage', title: 'ObGyn', iconSet: 'MaterialCommunityIcons' },
  { name: '(Medicine)', icon: 'stethoscope', title: 'IM', iconSet: 'MaterialCommunityIcons' },
  { name: '(Surgery)', icon: 'surgical-knife', title: 'Surgery', iconSet: 'Fontisto' },
  { name: '(Pediatrics)', icon: 'baby', title: 'Pediatrics', iconSet: 'MaterialCommunityIcons' },
  { name: '(About)', icon: 'information-outline', title: 'About', iconSet: 'MaterialCommunityIcons' },
];

// Tab Icon component
const TabIcon = ({ tab, color }) => {
  const IconComponent = tab.iconSet === 'Fontisto' ? Fontisto : MaterialCommunityIcons;
  return <IconComponent name={tab.icon} color={color} size={28} />;
};

const RootLayout = () => {
  // Styling for light mode with white background for the tab bar
  return (
    <>
      <StatusBar style="dark" />
    <Tabs
      initialRouteName="(1ObGyn)"
      screenOptions={({ route }) => ({
        // Use fixed light theme colors
        tabBarActiveTintColor: Colors.light.tint, // Active tab color for light mode
        headerShown: false,
        tabBarButton: HapticTab, // Haptic feedback on tab press
        tabBarStyle: {
          backgroundColor: '#f4f7fc',
          borderTopWidth: 0, // Remove the border line at the top
          elevation: 0, // Remove any elevation or shadow
          shadowOpacity: 0, // Ensure no shadow
        },
        tabBarIcon: ({ color }) => {
          // Clean the route name and find corresponding tab
          const tabName = route.name.replace(/\(|\)/g, '');
          const tab = tabsData.find((tab) => tab.name === `(${tabName})`);
          return <TabIcon tab={tab} color={color} />;
        },
      })}
    >
      {tabsData.map((tab, index) => (
        <Tabs.Screen
          key={index}
          name={tab.name}
          options={{
            title: tab.title, // Title for the tab
            tabBarIcon: ({ color }) => <TabIcon tab={tab} color={color} />,
          }}
        />
      ))}
    </Tabs>
    </>
  );
};

export default RootLayout;
