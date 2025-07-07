import React from "react";
import { View, Linking, Alert, StyleSheet, Image, Pressable } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { Text } from "react-native-paper"; 
import { MaterialCommunityIcons, FontAwesome } from "@expo/vector-icons";

export default function About() {
  const email = "HibirSystems@outlook.com";
  const telegramUrl = "https://t.me/HibirSystems";
  const websiteUrl = "https://www.hibirsystems.tech"; // Add your website URL here

  const handleEmail = () => {
    Linking.openURL(`mailto:${email}`).catch((err) => {
      Alert.alert("Error", "Unable to open email app");
    });
  };

  const handleTelegram = async () => {
    await Linking.openURL(telegramUrl).catch((err) => {
      Alert.alert("Error", "Unable to open Telegram");
    });
  };

  const handleWebsite = () => {
    Linking.openURL(websiteUrl).catch((err) => {
      Alert.alert("Error", "Unable to open website");
    });
  };

  return (
    <SafeAreaView style={styles.mainView}>
      {/* Header Section */}
      <View style={styles.headerView}>
        <Image
          source={require("../../assets/images/hibir.jpg")}
          style={styles.image}
        />
        <Text variant="headlineLarge" style={styles.name}>
          Hibir Systems <Text style={styles.registered}>®</Text>
        </Text>
        <Text variant="bodyMedium" style={styles.version}>
          Version 1.0
        </Text>
      </View>

      {/* Feedback Section */}
      <Text variant="titleMedium" style={styles.feedback}>
        Feedback
      </Text>

      {/* Action Buttons */}
      <View style={styles.buttonsContainer}>
        <Pressable
          onPress={handleEmail}
          style={({ pressed }) => [
            styles.button,
            { backgroundColor: pressed ? "#0056b3" : "#007BFF" },
          ]}
        >
          <MaterialCommunityIcons name="email" size={24} color="white" />
          <Text style={styles.buttonLabel}>Contact Us via Email</Text>
        </Pressable>

        <Pressable
          onPress={handleTelegram}
          style={({ pressed }) => [
            styles.button,
            { backgroundColor: pressed ? "#007ab9" : "#0088cc" },
          ]}
        >
          <FontAwesome name="telegram" size={24} color="white" />
          <Text style={styles.buttonLabel}>Join us on Telegram</Text>
        </Pressable>

        <Pressable
          onPress={handleWebsite}
          style={({ pressed }) => [
            styles.button,
            { backgroundColor: pressed ? "#0056b3" : "#28a745" }, // Green button for website
          ]}
        >
          <MaterialCommunityIcons name="web" size={24} color="white" />
          <Text style={styles.buttonLabel}>Visit Our Website</Text>
        </Pressable>
      </View>

      {/* Footer with All Rights Reserved */}
      <Text variant="bodyMedium" style={styles.footer}>
        © {new Date().getFullYear()} Hibir Systems. All rights reserved.
      </Text>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  mainView: {
    flex: 1,
    backgroundColor: "#f4f7fc", // Light gray background
    alignItems: "center",
    justifyContent: "center",
    padding: 20,
  },
  headerView: {
    alignItems: "center",
    marginBottom: 40,
  },
  image: {
    height: 100,
    width: 100,
    borderRadius: 50,
    marginBottom: 20,
    borderWidth: 3,
    borderColor: "#ddd", // Subtle border around the image
  },
  name: {
    fontSize: 32,
    fontWeight: "700",
    color: "#333",
    marginBottom: 5,
  },
  version: {
    fontSize: 16,
    color: "#777", // Lighter gray for version info
  },
  feedback: {
    fontSize: 18,
    fontWeight: "600",
    color: "#FFA500", // Gold color for the feedback section
    marginBottom: 20,
  },
  buttonsContainer: {
    width: "100%",
    alignItems: "center",
    marginTop: 20,
  },
  button: {
    marginVertical: 12,
    width: "80%",
    paddingVertical: 14,
    borderRadius: 8,
    flexDirection: "row",
    justifyContent: "center",
    alignItems: "center",
  },
  buttonLabel: {
    fontSize: 16,
    fontWeight: "500",
    color: "#fff", // White text on buttons for better contrast
    marginLeft: 10, // Space between icon and text
  },
  registered: {
    fontSize: 18, // Slightly smaller than the company name
    fontWeight: "normal", 
    verticalAlign: "top", // Align with the text better
    position: 'relative',
    color: "#333", // Same color as the main text
    marginLeft: 3, // A small margin for spacing
    top: -4,
  },
  footer: {
    fontSize: 12,
    fontWeight: "300",
    color: "#888", // Soft gray for footer text
    marginTop: 20,
    textAlign: "center",
  },
});
