import React, { useState } from "react";
import { ScrollView, View, Modal, TouchableOpacity } from "react-native";
import { Text, Button, Card, TextInput } from "react-native-paper";
import growthDataBoys from "./assets/wfhBoys.json"; // Update to correct JSON file
import growthDataGirls from "./assets/wfhGirls.json"; // Update to correct JSON file
import { styles } from "./assets/styles";

interface WFHProps {}

const WFH: React.FC<WFHProps> = () => {
  const [sex, setSex] = useState<"Male" | "Female" | "Select Sex">("Select Sex");
  const [height, setHeight] = useState<string>(""); // Height input
  const [weight, setWeight] = useState<string>(""); // Weight input
  const [visibleSexModal, setVisibleSexModal] = useState<boolean>(false);
  const [zScore, setZScore] = useState<number | null>(null);
  const [percentile, setPercentile] = useState<number | null>(null);

  const getLMSValues = (height: number) => {
    const data = sex === "Male" ? growthDataBoys : growthDataGirls;
    const closestRecord = data.find((record) => record.Height === height);
    if (closestRecord) {
      return { L: closestRecord.L, M: closestRecord.M, S: closestRecord.S };
    }
    return null;
  };

  const calculateZScore = (weight: number, height: number) => {
    const lmsValues = getLMSValues(height);
    if (lmsValues) {
      const { L, M, S } = lmsValues;
      return ((weight / M) ** L - 1) / (L * S); // Z-score formula
    } else {
      alert("No growth standard data found for the given height.");
      return null;
    }
  };

  const zToPercentile = (zScore: number) => {
    return Math.max(0.1, Math.min(99.9, 50 + 10 * zScore));
  };

  const handleCalculate = () => {
    const weightNum = parseFloat(weight);
    const heightNum = parseFloat(height);

    if (!isNaN(weightNum) && !isNaN(heightNum)) {
      const z = calculateZScore(weightNum, heightNum);
      if (z !== null) {
        setZScore(z);
        setPercentile(zToPercentile(z));
      }
    } else {
      alert("Please enter valid numbers for weight and height.");
    }
  };

  const interpretPercentile = (percentile: number | null) => {
    if (percentile === null) return "";
    if (percentile < 2) return "Underweight (Weight-for-height)";
    if (percentile >= 2 && percentile < 98) return "Normal weight";
    if (percentile >= 98) return "Overweight";
    return "";
  };

  const handleSexSelect = (selectedSex: "Male" | "Female") => {
    setSex(selectedSex);
    setVisibleSexModal(false);
  };

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        <Text style={styles.title}>Weight-for-Height Calculator</Text>
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
          *Please enter valid weight and height values to calculate the Z-score and percentile.
        </Text>
        </View>
        <View style={styles.card}>
            <TextInput
              label="Weight (kg)" // Weight input
              value={weight}
              onChangeText={setWeight}
              keyboardType="numeric"
              style={styles.input}
            />
            <TextInput
              label="Height (cm)" // Height input
              value={height}
              onChangeText={setHeight}
              keyboardType="numeric"
              style={styles.input}
            />

            <TouchableOpacity onPress={() => setVisibleSexModal(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{sex}</Text>
            </TouchableOpacity>

            <Modal visible={visibleSexModal} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  <TouchableOpacity onPress={() => handleSexSelect("Male")} style={styles.modalItem}>
                    <Text style={styles.modalItemText}>Male</Text>
                  </TouchableOpacity>
                  <TouchableOpacity onPress={() => handleSexSelect("Female")} style={styles.modalItem}>
                    <Text style={styles.modalItemText}>Female</Text>
                  </TouchableOpacity>
                </View>
              </View>
            </Modal>

            <Button mode="contained" onPress={handleCalculate} style={styles.button}>
              Calculate
            </Button>

            {zScore !== null && percentile !== null && (
              <>
                <Text style={styles.result}>
                  Z-score: {zScore.toFixed(1)}
                </Text>
                <Text style={styles.result}>
                  Percentile: {percentile.toFixed(1)}
                </Text>
                <Text style={styles.result}>
                  Interpretation: {interpretPercentile(percentile)}
                </Text>
              </>
            )}
        </View>
      </ScrollView>
    </View>
  );
};

export default WFH;
