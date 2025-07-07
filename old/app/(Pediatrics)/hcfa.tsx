import React, { useState } from "react";
import { ScrollView, View, Modal, TouchableOpacity } from "react-native";
import { Text, Button, Card, TextInput, Divider } from "react-native-paper";
import growthDataBoys from "./assets/hcfaBoys.json";
import growthDataGirls from "./assets/hcfaGirls.json";
import { styles } from "./assets/styles"; // Shared styles

interface HC4ageProps {}

const HC4age: React.FC<HC4ageProps> = () => {
  const [sex, setSex] = useState<"Male" | "Female" | "Select Sex">("Select Sex");
  const [years, setYears] = useState<string>("");
  const [months, setMonths] = useState<string>("");
  const [days, setDays] = useState<string>("");
  const [headCircumference, setHeadCircumference] = useState<string>("");

  const [visibleSexModal, setVisibleSexModal] = useState<boolean>(false);
  const [zScore, setZScore] = useState<number | null>(null);
  const [percentile, setPercentile] = useState<number | null>(null);

  // Function to fetch L, M, S values for a given age (in days)
  const getLMSValues = (ageInDays: number) => {
    const data = sex === "Male" ? growthDataBoys : growthDataGirls;
    const closestRecord = data.find((record) => record.Day === ageInDays);
    if (closestRecord) {
      return { L: closestRecord.L, M: closestRecord.M, S: closestRecord.S };
    }
    return null;
  };

  // Convert input years, months, days to total days
  const calculateAgeInDays = () => {
    const y = parseInt(years) || 0;
    const m = parseInt(months) || 0;
    const d = parseInt(days) || 0;
    return y * 365 + m * 30 + d; // Approximate month as 30 days
  };

  const calculateZScore = (headCircumference: number, ageInDays: number) => {
    const lmsValues = getLMSValues(ageInDays);
    if (lmsValues) {
      const { L, M, S } = lmsValues;
      return ((headCircumference / M) ** L - 1) / (L * S);
    } else {
      alert("No growth standard data found for the given age.");
      return null;
    }
  };

  const zToPercentile = (zScore: number) => {
    return Math.max(0.1, Math.min(99.9, 50 + 10 * zScore));
  };

  const handleCalculate = () => {
    const ageInDays = calculateAgeInDays();
    const headCircumferenceNum = parseFloat(headCircumference);

    if (ageInDays >= 0 && !isNaN(headCircumferenceNum)) { // Check for ageInDays >= 0 to include newborns
      const z = calculateZScore(headCircumferenceNum, ageInDays);
      if (z !== null) {
        setZScore(z);
        setPercentile(zToPercentile(z));
      }
    } else {
      alert("Please enter valid numbers for age and head circumference.");
    }
  };

  const interpretPercentile = (percentile: number | null) => {
    if (percentile === null) return "";
    if (percentile < 2) return "Microcephaly";
    if (percentile >= 2 && percentile < 98) return "Normal head circumference";
    if (percentile >= 98) return "Macrocephaly";
    return "";
  };

  const handleSexSelect = (selectedSex: "Male" | "Female") => {
    setSex(selectedSex);
    setVisibleSexModal(false);
  };

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        <Text style={styles.title}>Head Circumference for Age</Text>
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
          *If the child's age is less than the respective value, please leave the field empty or set it to zero.
        </Text>
        </View>

        <View style={styles.card}>
            {/* Head Circumference Input */}
            <TextInput
              label="Head Circumference (cm)"
              value={headCircumference}
              onChangeText={setHeadCircumference}
              keyboardType="numeric"
              style={styles.input}
            />

            {/* Age Inputs */}
            <TextInput
              label="Age (years)"
              value={years}
              onChangeText={setYears}
              keyboardType="numeric"
              placeholder="Enter if age ≥ 1 year"
              style={styles.input}
            />

            <TextInput
              label="Age (months)"
              value={months}
              onChangeText={setMonths}
              keyboardType="numeric"
              placeholder="Enter if age ≥ 1 month"
              style={styles.input}
            />

            <TextInput
              label="Age (days)"
              value={days}
              onChangeText={setDays}
              keyboardType="numeric"
              placeholder="Enter age as zero for newborns."
              style={styles.input}
            />

            {/* Sex Selection Modal */}
            <TouchableOpacity onPress={() => setVisibleSexModal(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{sex}</Text>
            </TouchableOpacity>
            <Modal visible={visibleSexModal} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  <TouchableOpacity
                    onPress={() => handleSexSelect("Male")}
                    style={styles.modalItem}
                  >
                    <Text style={styles.modalItemText}>Male</Text>
                  </TouchableOpacity>
                  <TouchableOpacity
                    onPress={() => handleSexSelect("Female")}
                    style={styles.modalItem}
                  >
                    <Text style={styles.modalItemText}>Female</Text>
                  </TouchableOpacity>
                </View>
              </View>
            </Modal>

            {/* Calculate Button */}
            <Button
              mode="contained"
              onPress={handleCalculate}
              style={styles.button}
            >
              Calculate
            </Button>

            <Divider style={styles.divider} />

            {/* Results */}
            {zScore !== null && percentile !== null && (
              <View style={styles.resultContainer}>
                <Text style={styles.result}>Z-score: {zScore.toFixed(1)}</Text>
                <Text style={styles.result}>Percentile: {percentile.toFixed(1)}</Text>
                <Text style={styles.result}>
                  Interpretation: {interpretPercentile(percentile)}
                </Text>
              </View>
            )}
        </View>
      </ScrollView>
    </View>
  );
};

export default HC4age;
