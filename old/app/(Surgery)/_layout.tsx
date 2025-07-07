// _layout.tsx
import { Stack } from "expo-router";
import React from "react";

export default function RootLayout() {
  return (
    <Stack>
      <Stack.Screen 
        name="index" 
        options={{
          headerShown: false,
          headerTitleAlign: 'center',
        }} 
      />
      <Stack.Screen 
        name="Parkland" 
        options={{ 
          title: 'Burn Resuscitation Calculator',
          headerShown: false, 
        }} 
      />
      <Stack.Screen 
        name="Braden" 
        options={{ 
          title: 'Braden Score Calculator',
          headerShown: false, 
        }} 
      />
    </Stack>
  );
}
