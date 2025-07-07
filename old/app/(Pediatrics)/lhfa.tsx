import React, { useState } from "react";
import { View, ScrollView, Modal, TouchableOpacity } from "react-native";
import { Text, Button, Card, Divider, TextInput } from "react-native-paper";
import growthDataBoys from "./assets/lhfaBoys.json"; // Update to correct JSON file
import growthDataGirls from "./assets/lhfaGirls.json"; // Update to correct JSON file
import { styles } from "./assets/styles";

interface LH4ageProps {}

const LH4age: React.FC<LH4ageProps> = () => {
  const [sex, setSex] = useState<"Male" | "Female" | "Select Sex">("Select Sex");
  const [years, setYears] = useState<string>("");
  const [months, setMonths] = useState<string>("");
  const [days, setDays] = useState<string>("");
  const [lengthHeight, setLengthHeight] = useState<string>("");

  const [visibleSexModal, setVisibleSexModal] = useState<boolean>(false);
  const [zScore, setZScore] = useState<number | null>(null);
  const [percentile, setPercentile] = useState<number | null>(null);

  const getLMSValues = (ageInDays: number) => {
    const data = sex === "Male" ? growthDataBoys : growthDataGirls;
    const closestRecord = data.find((record) => record.Day === ageInDays);
    if (closestRecord) {
      return { L: closestRecord.L, M: closestRecord.M, S: closestRecord.S };
    }
    return null;
  };

  const calculateAgeInDays = () => {
    const y = parseInt(years) || 0;
    const m = parseInt(months) || 0;
    const d = parseInt(days) || 0;
    return y * 365 + m * 30 + d; // Approximate month as 30 days
  };

  const calculateZScore = (lengthHeight: number, ageInDays: number) => {
    const lmsValues = getLMSValues(ageInDays);
    if (lmsValues) {
      const { L, M, S } = lmsValues;
      return ((lengthHeight / M) ** L - 1) / (L * S); // Z-score formula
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
    const lengthHeightNum = parseFloat(lengthHeight);

    if (ageInDays >= 0 && !isNaN(lengthHeightNum)) { // Check for ageInDays >= 0 to include newborns
      const z = calculateZScore(lengthHeightNum, ageInDays);
      if (z !== null) {
        setZScore(z);
        setPercentile(zToPercentile(z));
      }
    } else {
      alert("Please enter valid numbers for age and length/height.");
    }
  };

  const interpretPercentile = (percentile: number | null) => {
    if (percentile === null) return "";
    if (percentile < 2) return "Stunted growth (Height-for-age)";
    if (percentile >= 2 && percentile < 98) return "Normal height";
    if (percentile >= 98) return "Tall stature";
    return "";
  };

  const handleSexSelect = (selectedSex: "Male" | "Female") => {
    setSex(selectedSex);
    setVisibleSexModal(false);
  };

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        {/* Title */}
        <Text style={styles.title}>Head Circumference for Age</Text>

        {/* Note */}
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
            *If the child's age is less than the respective value, please leave the field empty or set it to zero.
          </Text>
        </View>

        <View style={styles.card}>
            {/* Length/Height Input */}
            <TextInput
              label="Length/Height (cm)"
              value={lengthHeight}
              onChangeText={setLengthHeight}
              keyboardType="numeric"
              style={styles.input}
            />

            <Divider style={styles.divider} />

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

            <Divider style={styles.divider} />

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

            <Divider style={styles.divider} />

            {/* Calculate Button */}
            <Button
              mode="contained"
              onPress={handleCalculate}
              style={styles.button}
            >
              Calculate
            </Button>

            {/* Results */}
            {zScore !== null && percentile !== null && (
              <View style={styles.resultContainer}>
                <Text style={styles.result}>
                  Z-score: {zScore.toFixed(1)}
                </Text>
                <Text style={styles.result}>
                  Percentile: {percentile.toFixed(1)}
                </Text>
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

export default LH4age;
