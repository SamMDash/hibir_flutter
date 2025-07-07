import React, { useState } from "react";
import { View, ScrollView, Text } from "react-native";
import { Button, TextInput, Card } from "react-native-paper";
import { styles } from './assets/styles'; // Import the shared styles

const BurnResuscitationCalculator: React.FC = () => {
  const [weight, setWeight] = useState<string>("");
  const [burnArea, setBurnArea] = useState<string>("");
  const [totalCrystalloid, setTotalCrystalloid] = useState<number | null>(null);
  const [rateFirst8Hours, setRateFirst8Hours] = useState<number | null>(null);
  const [rateNext16Hours, setRateNext16Hours] = useState<number | null>(null);

  const calculateFluidResuscitation = () => {
    const weightValue = parseFloat(weight);
    const burnAreaValue = parseFloat(burnArea);

    if (isNaN(weightValue) || isNaN(burnAreaValue) || weightValue <= 0 || burnAreaValue < 0) {
      setTotalCrystalloid(null);
      setRateFirst8Hours(null);
      setRateNext16Hours(null);
      return;
    }

    const totalCrystalloidValue = 4 * weightValue * burnAreaValue;
    const rateFirst8HoursValue = totalCrystalloidValue / 16;
    const rateNext16HoursValue = totalCrystalloidValue / 32;

    setTotalCrystalloid(totalCrystalloidValue);
    setRateFirst8Hours(rateFirst8HoursValue);
    setRateNext16Hours(rateNext16HoursValue);
  };

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        {/* Title */}
        <Text style={styles.title}>Parkland Crystalloid Estimate Calculator</Text>

        {/* Input Fields and Calculation Button */}
        <View style={styles.card}>
            <TextInput
              label="Weight (kg)"
              value={weight}
              onChangeText={setWeight}
              keyboardType="numeric"
              style={styles.input}
            />
            <TextInput
              label="Percent Burn Area Deeper than Epidermis (%)"
              value={burnArea}
              onChangeText={setBurnArea}
              keyboardType="numeric"
              style={styles.input}
            />
            <Button
              mode="contained"
              onPress={calculateFluidResuscitation}
              style={styles.button}
            >
              Calculate Fluid Resuscitation
            </Button>

            {/* Display Results */}
            <View style={styles.resultContainer}>
              <Text style={styles.result}>
                Total Crystalloid for First 24 Hours: {totalCrystalloid !== null ? `${totalCrystalloid.toFixed(2)} mL` : ''}
              </Text>
              <Text style={styles.result}>
                Rate for First 8 Hours: {rateFirst8Hours !== null ? `${rateFirst8Hours.toFixed(2)} mL/hr` : ''}
              </Text>
              <Text style={styles.result}>
                Rate for Next 16 Hours: {rateNext16Hours !== null ? `${rateNext16Hours.toFixed(2)} mL/hr` : ''}
              </Text>
            </View>

            {/* Notes Section */}
            <View style={styles.notesContainer}>
              <Text style={styles.generalNote}>
                Fluid needs calculated according to the Parkland formula provide only a guide to baseline fluid requirements in patients with major burns. Superficial burns are not included in the calculation.
              </Text>
              <Text style={styles.generalNote}>
                Patients with burn shock require immediate, aggressive IV fluid resuscitation, and their fluid needs can exceed those estimated by the Parkland formula.
              </Text>
              <Text style={styles.generalNote}>
                The fluid needs of burn patients vary widely. Use physiologic parameters (e.g., blood pressure, pulse, urine output) to determine the adequacy of fluid resuscitation.
              </Text>
              <Text style={styles.generalNote}>
                Children with major burns have additional fluid needs.
              </Text>
              <Text style={styles.generalNote}>
                Burns deeper than the epidermis include full-thickness, deep partial-thickness, and superficial partial-thickness burns.
              </Text>
            </View>
        </View>
      </ScrollView>
    </View>
  );
};

export default BurnResuscitationCalculator;
