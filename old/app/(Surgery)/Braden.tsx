import React, { useState } from "react";
import { View, ScrollView, Text, Modal, TouchableOpacity } from "react-native";
import { Button, Card } from "react-native-paper";
import { styles } from './assets/styles'; // Import the shared styles

const BradenScoreCalculator: React.FC = () => {
  const [sensoryPerception, setSensoryPerception] = useState<string>("");
  const [moisture, setMoisture] = useState<string>("");
  const [activity, setActivity] = useState<string>("");
  const [mobility, setMobility] = useState<string>("");
  const [nutrition, setNutrition] = useState<string>("");
  const [frictionShear, setFrictionShear] = useState<string>("");

  const [visibleSensory, setVisibleSensory] = useState<boolean>(false);
  const [visibleMoisture, setVisibleMoisture] = useState<boolean>(false);
  const [visibleActivity, setVisibleActivity] = useState<boolean>(false);
  const [visibleMobility, setVisibleMobility] = useState<boolean>(false);
  const [visibleNutrition, setVisibleNutrition] = useState<boolean>(false);
  const [visibleFrictionShear, setVisibleFrictionShear] = useState<boolean>(false);

  const sensoryOptions = [
    { label: "Completely limited (1 point)", value: "1" },
    { label: "Very limited (2 points)", value: "2" },
    { label: "Slightly limited (3 points)", value: "3" },
    { label: "No limitation (4 points)", value: "4" },
  ];

  const moistureOptions = [
    { label: "Constantly moist (1 point)", value: "1" },
    { label: "Moist (2 points)", value: "2" },
    { label: "Occasionally moist (3 points)", value: "3" },
    { label: "Rarely moist (4 points)", value: "4" },
  ];

  const activityOptions = [
    { label: "Bedfast (1 point)", value: "1" },
    { label: "Chairfast (2 points)", value: "2" },
    { label: "Slight limitation (3 points)", value: "3" },
    { label: "No limitation (4 points)", value: "4" },
  ];

  const mobilityOptions = [
    { label: "Immobile (1 point)", value: "1" },
    { label: "Quite limited (2 points)", value: "2" },
    { label: "Slight limitation (3 points)", value: "3" },
    { label: "Normal mobility (4 points)", value: "4" },
  ];

  const nutritionOptions = [
    { label: "Very poor (1 point)", value: "1" },
    { label: "Inadequate (2 points)", value: "2" },
    { label: "Adequate (3 points)", value: "3" },
    { label: "Excellent (4 points)", value: "4" },
  ];

  const frictionShearOptions = [
    { label: "Problematic (1 point)", value: "1" },
    { label: "Potentially problematic (2 points)", value: "2" },
    { label: "None (3 points)", value: "3" },
  ];

  const handleSelect = (category: string, value: string) => {
    switch (category) {
      case "sensory":
        setSensoryPerception(value);
        setVisibleSensory(false);
        break;
      case "moisture":
        setMoisture(value);
        setVisibleMoisture(false);
        break;
      case "activity":
        setActivity(value);
        setVisibleActivity(false);
        break;
      case "mobility":
        setMobility(value);
        setVisibleMobility(false);
        break;
      case "nutrition":
        setNutrition(value);
        setVisibleNutrition(false);
        break;
      case "frictionShear":
        setFrictionShear(value);
        setVisibleFrictionShear(false);
        break;
      default:
        break;
    }
  };

  const calculateScore = () => {
    const score =
      parseInt(sensoryPerception || "0", 10) +
      parseInt(moisture || "0", 10) +
      parseInt(activity || "0", 10) +
      parseInt(mobility || "0", 10) +
      parseInt(nutrition || "0", 10) +
      parseInt(frictionShear || "0", 10);
    return score;
  };

  const getRiskLevel = (score: number) => {
    if (score >= 17) return "Minimal risk";
    if (score >= 15) return "Low risk";
    if (score >= 13) return "Moderate risk";
    return "High risk";
  };

  const score = calculateScore();
  const riskLevel = getRiskLevel(score);

  const allSelected =
    sensoryPerception && moisture && activity && mobility && nutrition && frictionShear;

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        {/* Title */}
        <Text style={styles.title}>Braden Scale Score Calculator</Text>

        {/* Optional Note */}
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
            The Braden Scale is used to predict the risk of pressure ulcers based on sensory perception, moisture, activity, mobility, nutrition, and friction/shear.
            Please select the appropriate values for each category to calculate the score.
          </Text>
        </View>

        {/* Card containing the form */}
        <View style={styles.card}>
            {/* Sensory Perception */}
            <TouchableOpacity onPress={() => setVisibleSensory(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>
                {sensoryPerception ? `Sensory Perception: ${sensoryPerception}` : "Select Sensory Perception"}
              </Text>
            </TouchableOpacity>
            <Modal visible={visibleSensory} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {sensoryOptions.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("sensory", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Moisture */}
            <TouchableOpacity onPress={() => setVisibleMoisture(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>
                {moisture ? `Moisture: ${moisture}` : "Select Moisture"}
              </Text>
            </TouchableOpacity>
            <Modal visible={visibleMoisture} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {moistureOptions.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("moisture", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Activity */}
            <TouchableOpacity onPress={() => setVisibleActivity(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>
                {activity ? `Activity: ${activity}` : "Select Activity"}
              </Text>
            </TouchableOpacity>
            <Modal visible={visibleActivity} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {activityOptions.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("activity", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Mobility */}
            <TouchableOpacity onPress={() => setVisibleMobility(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>
                {mobility ? `Mobility: ${mobility}` : "Select Mobility"}
              </Text>
            </TouchableOpacity>
            <Modal visible={visibleMobility} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {mobilityOptions.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("mobility", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Nutrition */}
            <TouchableOpacity onPress={() => setVisibleNutrition(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>
                {nutrition ? `Nutrition: ${nutrition}` : "Select Nutrition"}
              </Text>
            </TouchableOpacity>
            <Modal visible={visibleNutrition} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {nutritionOptions.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("nutrition", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Friction/Shear */}
            <TouchableOpacity onPress={() => setVisibleFrictionShear(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>
                {frictionShear ? `Friction/Shear: ${frictionShear}` : "Select Friction/Shear"}
              </Text>
            </TouchableOpacity>
            <Modal visible={visibleFrictionShear} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {frictionShearOptions.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("frictionShear", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Submit Button */}
            <Button
              mode="contained"
              onPress={() => alert(`Braden Score: ${score}, Risk Level: ${riskLevel}`)}
              disabled={!allSelected}
            >
              Calculate
            </Button>
        </View>
      </ScrollView>
    </View>
  );
};

export default BradenScoreCalculator;
