import React, { useState } from "react";
import { View, ScrollView, Modal, TouchableOpacity, Text} from "react-native";
import { styles } from './assets/styles'; // Import your shared styles
import {TextInput, Button, Card, Divider } from 'react-native-paper'

const Curb65: React.FC = () => {
  const [confusion, setConfusion] = useState<string>("");
  const [urea, setUrea] = useState<string>("");
  const [respiratoryRate, setRespiratoryRate] = useState<string>("");
  const [bloodPressure, setBloodPressure] = useState<string>("");
  const [age, setAge] = useState<string>("");
  const [score, setScore] = useState<number | null>(null);

  const [visibleConfusionModal, setVisibleConfusionModal] = useState<boolean>(false);

  const confusionOptions = [
    { label: "Yes", value: "yes" },
    { label: "No", value: "no" },
  ];

  const handleSelectConfusion = (value: string) => {
    setConfusion(value);
    setVisibleConfusionModal(false);
  };

  const handleCalculate = () => {
    let totalScore = 0;

    // Check for confusion
    if (confusion === "yes") totalScore += 1;

    // Check for urea level (assume input is in mmol/L)
    const ureaValue = parseFloat(urea);
    if (ureaValue > 7) totalScore += 1;

    // Check for respiratory rate
    const respiratoryRateValue = parseFloat(respiratoryRate);
    if (respiratoryRateValue >= 30) totalScore += 1;

    // Check for blood pressure
    const [systolic, diastolic] = bloodPressure.split('/').map(val => parseFloat(val));
    if (systolic < 90 || diastolic <= 60) totalScore += 1;

    // Check for age
    const ageValue = parseInt(age, 10);
    if (ageValue >= 65) totalScore += 1;

    setScore(totalScore);
  };

  const allSelected = confusion && urea && respiratoryRate && bloodPressure && age;

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        {/* Title */}
        <Text style={styles.title}>CURB-65 Severity Score Calculator</Text>
        {/* Optional Note */}
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
            The CURB-65 score assesses the severity of pneumonia based on clinical factors.
            Make sure to fill all fields for an accurate result.
          </Text>
        </View>

        <View style={styles.card}>
            {/* Confusion Modal */}
            <TouchableOpacity onPress={() => setVisibleConfusionModal(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{confusion ? `Confusion: ${confusion}` : "Select Confusion"}</Text>
            </TouchableOpacity>
            <Modal visible={visibleConfusionModal} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {confusionOptions.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelectConfusion(option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Input Fields */}
            <View>
              <TextInput
                label="Blood Urea Nitrogen (BUN) in mmol/L"
                value={urea}
                onChangeText={setUrea}
                keyboardType="numeric"
                style={styles.input}
              />
              <TextInput
                label="Respiratory Rate (breaths/min)"
                value={respiratoryRate}
                onChangeText={setRespiratoryRate}
                keyboardType="numeric"
                style={styles.input}
              />
              <TextInput
                label="Blood Pressure (systolic/diastolic)"
                value={bloodPressure}
                onChangeText={setBloodPressure}
                style={styles.input}
              />
              <TextInput
                label="Age (years)"
                value={age}
                onChangeText={setAge}
                keyboardType="numeric"
                style={styles.input}
              />
            </View>

            <Button
              mode="contained"
              onPress={handleCalculate}
              style={styles.button}
              disabled={!allSelected} // Disable button until all fields are filled
            >
              Calculate Score
            </Button>

            {/* Show Result */}
            {score !== null && (
              <View style={styles.resultContainer}>
                <Text style={styles.result}>CURB-65 Score: {score}</Text>
              </View>
            )}

            {/* General Notes */}
            <View style={styles.notesContainer}>
              <Text style={styles.generalNote}>
                {`0 to 1 point: Low severity (risk of death <3%)`}
              </Text>
              <Text style={styles.generalNote}>
                {`2 points: Moderate severity (risk of death 9%)`}
              </Text>
              <Text style={styles.generalNote}>
                {`3 to 5 points: High severity (risk of death 15 to 40%)`}
              </Text>
            </View>
        </View>
      </ScrollView>
    </View>
  );
};

export default Curb65;
