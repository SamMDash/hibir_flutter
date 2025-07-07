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
        name="Apgar" 
        options={{ 
          headerShown: false,
        }} 
      />
      <Stack.Screen 
        name="hcfa" 
        options={{ 
          headerShown: false,
        }} 
      />
      <Stack.Screen 
        name="lhfa" 
        options={{ 
          headerShown: false,
        }} 
      />
      <Stack.Screen 
        name="wfa" 
        options={{ 
          headerShown: false,
        }} 
      />
      <Stack.Screen 
        name="wfh" 
        options={{ 
          headerShown: false,
        }} 
      />
      <Stack.Screen 
        name="mf" 
        options={{ 
          headerShown: false,
        }} 
      />
    </Stack>
  );
}
