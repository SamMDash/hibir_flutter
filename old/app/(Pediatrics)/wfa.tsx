import React, { useState } from "react";
import { ScrollView, View, Modal, TouchableOpacity } from "react-native";
import { Text, Button, Card, TextInput, Divider } from "react-native-paper";
import growthDataBoys from "./assets/wfaBoys.json"; // Update to correct JSON file
import growthDataGirls from "./assets/wfaGirls.json"; // Update to correct JSON file
import { styles } from "./assets/styles";

interface WFAProps {}

const WFA: React.FC<WFAProps> = () => {
  const [sex, setSex] = useState<"Male" | "Female" | "Select Sex">("Select Sex");
  const [years, setYears] = useState<string>("");
  const [months, setMonths] = useState<string>("");
  const [days, setDays] = useState<string>(""); 
  const [weight, setWeight] = useState<string>(""); 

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
    return y * 365 + m * 30 + d; 
  };

  const calculateZScore = (weight: number, ageInDays: number) => {
    const lmsValues = getLMSValues(ageInDays);
    if (lmsValues) {
      const { L, M, S } = lmsValues;
      return ((weight / M) ** L - 1) / (L * S); 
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
    const weightNum = parseFloat(weight); 

    if (ageInDays >= 0 && !isNaN(weightNum)) { 
      const z = calculateZScore(weightNum, ageInDays);
      if (z !== null) {
        setZScore(z);
        setPercentile(zToPercentile(z));
      }
    } else {
      alert("Please enter valid numbers for age and weight.");
    }
  };

  const interpretPercentile = (percentile: number | null) => {
    if (percentile === null) return "";
    if (percentile < 2) return "Underweight (Weight-for-age)";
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
        <Text style={styles.title}>Weight-for-Age Calculator</Text>
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
          *If the child's age is less than the respective value, please leave the field empty or set it to zero.
        </Text>
        </View>
        <View style={styles.card}>
            <TextInput
              label="Weight (kg)" 
              value={weight}
              onChangeText={setWeight} 
              keyboardType="numeric"
              style={styles.input}
            />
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

            <Divider style={styles.divider} />

            {zScore !== null && percentile !== null && (
              <>
                <Text style={styles.result}>Z-score: {zScore.toFixed(1)}</Text>
                <Text style={styles.result}>Percentile: {percentile.toFixed(1)}</Text>
                <Text style={styles.result}>Interpretation: {interpretPercentile(percentile)}</Text>
              </>
            )}
        </View>
      </ScrollView>
    </View>
  );
};

export default WFA;
