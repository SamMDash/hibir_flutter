import { Stack } from "expo-router";
import React from "react";

export default function RootLayout() {
  return (
    <Stack>
      <Stack.Screen
        name="index"
        options={{
          headerShown: false,
          headerTitleAlign: "center",
        }}
      />
      <Stack.Screen
        name="CHA2DS2VASc"
        options={{
          headerShown: false,
          title: "CHA2DS2-VASc Calculator",
        }}
      />
      <Stack.Screen
        name="Curb65"
        options={{
          headerShown: false,
          title: "CURB-65 Calculator",
        }}
      />
      <Stack.Screen
        name="DVT"
        options={{
          headerShown: false,
          title: "Wells Score Calculator",
        }}
      />
      <Stack.Screen
        name="Sofa"
        options={{
          headerShown: false,
          title: "SOFA Score Calculator",
        }}
      />
    </Stack>
  );
}
