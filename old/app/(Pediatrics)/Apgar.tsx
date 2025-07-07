import React, { useState } from "react";
import { View, ScrollView, Modal, TouchableOpacity } from "react-native";
import { Text, Button, Card, Divider } from "react-native-paper";
import { styles } from "./assets/styles"; // Assuming styles are imported here

interface Option {
  label: string;
  value: string;
}

interface Selections {
  heartRate: string | null;
  lungMaturity: string | null;
  muscleTone: string | null;
  skinColor: string | null;
  reflexResponse: string | null;
}

const Apgar: React.FC = () => {
  const [selections, setSelections] = useState<Selections>({
    heartRate: null,
    lungMaturity: null,
    muscleTone: null,
    skinColor: null,
    reflexResponse: null,
  });

  const [visibleModal, setVisibleModal] = useState<{ [key: string]: boolean }>({
    heartRate: false,
    lungMaturity: false,
    muscleTone: false,
    skinColor: false,
    reflexResponse: false,
  });

  const [totalScore, setTotalScore] = useState<number | null>(null);

  const options: Record<string, Option[]> = {
    heartRate: [
      { label: "100 beats/minute or more", value: "2" },
      { label: "Less than 100", value: "1" },
      { label: "None", value: "0" },
    ],
    lungMaturity: [
      { label: "Regular breathing", value: "2" },
      { label: "Irregular", value: "1" },
      { label: "None", value: "0" },
    ],
    muscleTone: [
      { label: "Active", value: "2" },
      { label: "Moderate", value: "1" },
      { label: "Limp", value: "0" },
    ],
    skinColor: [
      { label: "Pink", value: "2" },
      { label: "Bluish extremities", value: "1" },
      { label: "Totally blue", value: "0" },
    ],
    reflexResponse: [
      { label: "Crying", value: "2" },
      { label: "Whimpering", value: "1" },
      { label: "Silence", value: "0" },
    ],
  };

  const getLabelFromValue = (value: string | null, optionList: Option[]) => {
    const option = optionList.find((o) => o.value === value);
    return option ? option.label : "";
  };

  const handleCalculate = () => {
    const { heartRate, lungMaturity, muscleTone, skinColor, reflexResponse } = selections;
    if (heartRate && lungMaturity && muscleTone && skinColor && reflexResponse) {
      const score = [
        parseFloat(heartRate),
        parseFloat(lungMaturity),
        parseFloat(muscleTone),
        parseFloat(skinColor),
        parseFloat(reflexResponse),
      ].reduce((acc, curr) => acc + curr, 0);

      setTotalScore(score);
    } else {
      alert("Please complete all fields.");
    }
  };

  const handleSelect = (key: keyof Selections, value: string) => {
    setSelections((prev) => ({ ...prev, [key]: value }));
    setVisibleModal((prev) => ({ ...prev, [key]: false }));
  };

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        {/* Title */}
        <Text style={styles.title}>Apgar Score Calculator</Text>

        {/* Optional Note */}
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
            This calculator helps evaluate the newborn's health condition based on the Apgar score. Select all options for an accurate result.
          </Text>
        </View>

        <View style={styles.card}>
            {/* Heart Rate Modal */}
            <TouchableOpacity onPress={() => setVisibleModal({ ...visibleModal, heartRate: true })} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{getLabelFromValue(selections.heartRate, options.heartRate) || "Select Heart Rate"}</Text>
            </TouchableOpacity>
            <Modal visible={visibleModal.heartRate} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {options.heartRate.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("heartRate", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Lung Maturity Modal */}
            <TouchableOpacity onPress={() => setVisibleModal({ ...visibleModal, lungMaturity: true })} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{getLabelFromValue(selections.lungMaturity, options.lungMaturity) || "Select Lung Maturity"}</Text>
            </TouchableOpacity>
            <Modal visible={visibleModal.lungMaturity} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {options.lungMaturity.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("lungMaturity", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Muscle Tone Modal */}
            <TouchableOpacity onPress={() => setVisibleModal({ ...visibleModal, muscleTone: true })} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{getLabelFromValue(selections.muscleTone, options.muscleTone) || "Select Muscle Tone"}</Text>
            </TouchableOpacity>
            <Modal visible={visibleModal.muscleTone} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {options.muscleTone.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("muscleTone", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Skin Color Modal */}
            <TouchableOpacity onPress={() => setVisibleModal({ ...visibleModal, skinColor: true })} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{getLabelFromValue(selections.skinColor, options.skinColor) || "Select Skin Color"}</Text>
            </TouchableOpacity>
            <Modal visible={visibleModal.skinColor} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {options.skinColor.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("skinColor", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Reflex Response Modal */}
            <TouchableOpacity onPress={() => setVisibleModal({ ...visibleModal, reflexResponse: true })} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{getLabelFromValue(selections.reflexResponse, options.reflexResponse) || "Select Reflex Response"}</Text>
            </TouchableOpacity>
            <Modal visible={visibleModal.reflexResponse} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {options.reflexResponse.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => handleSelect("reflexResponse", option.value)}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            {/* Calculate Button */}
            <Button mode="contained" onPress={handleCalculate} style={styles.button}>
              Calculate Apgar Score
            </Button>

            {/* Display Result */}
            {totalScore !== null && (
              <View style={styles.resultContainer}>
                <Text style={styles.result}>Apgar Score: {totalScore}</Text>
                <Text style={styles.result}>
                  {totalScore >= 7 ? "Normal" : "Distress"}
                </Text>
              </View>
            )}
        </View>
      </ScrollView>
    </View>
  );
};

export default Apgar;
