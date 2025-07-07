import React, { useState } from "react";
import { ScrollView, View } from "react-native";
import { Text, Button, Card, TextInput, Divider } from "react-native-paper";
import { styles } from "./assets/styles"; // Adjust the path according to your structure

const MaintenanceFluidCalculator: React.FC = () => {
  const [weight, setWeight] = useState(""); // Patient weight
  const [highConc, setHighConc] = useState(""); // Highest concentration
  const [lowConc, setLowConc] = useState(""); // Lowest concentration
  const [desiredConc, setDesiredConc] = useState(""); // Desired concentration
  const [result, setResult] = useState<any[]>([]);

  // Calculate total fluid volume over 24 hours based on weight
  const calculateTotalFluid = (weight: number) => {
    let totalFluid: number;
    if (weight <= 10) {
      totalFluid = weight * 100; // ml for first 10 kg
    } else if (weight <= 20) {
      totalFluid = 1000 + (weight - 10) * 50; // ml for 10-20 kg
    } else {
      totalFluid = 1500 + (weight - 20) * 20; // ml for >20 kg
    }

    // Cap at 2400 ml/day for weights > 20 kg
    if (totalFluid > 2400) {
      totalFluid = 2400;
    }

    return totalFluid;
  };

  const handleCalculate = () => {
    const wt = parseFloat(weight);
    const lowestConc = parseFloat(lowConc) || 0; // Default to 0 if empty
    const x = parseFloat(desiredConc) || 10; // Default to D10 if empty
    const a = parseFloat(highConc) || 40; // Default to 40 if empty

    // Validate inputs
    if (isNaN(wt) || wt <= 0) {
      alert("Please enter a valid weight.");
      return;
    }
    if (isNaN(a) || isNaN(x) || lowestConc > x) {
      alert("Ensure that concentrations are valid numbers and lowest concentration is less than or equal to the desired concentration.");
      return;
    }

    // Calculate total fluid volume (MF)
    let totalMF = calculateTotalFluid(wt);

    // Calculate the volumes for saline and D10%
    const Va = (1 / 3) * totalMF; // Volume of normal saline (1/3 of total MF)
    const Vb = (2 / 3) * totalMF; // Volume of D10 (2/3 of total MF)

    // Mixing concentrations:
    const Vt = Vb; // We use Vb as the target volume for D10%

    // Correct mixing formula to achieve the desired D concentration
    const Va24 = ((x - lowestConc) * Vt) / (a - lowestConc); // Volume of more concentrated fluid (D40%)
    const Vb24 = Vt - Va24; // Volume of less concentrated fluid (Normal Saline)

    // Calculate for 8 hours (1/3 of 24 hrs)
    const Va8 = Va24 / 3; // Volume of more concentrated fluid (D40%) for 8 hrs
    const Vb8 = Vb24 / 3; // Volume of Normal Saline for 8 hrs

    // Determine concentration labels
    const highConcLabel = a === 0 ? "Normal Saline" : `D${a}%`;
    const lowConcLabel = lowestConc === 0 ? "Normal Saline" : `D${lowestConc}%`;

    // Calculate drops per minute
    const totalVolume8hrs = totalMF / 3; // Total volume for 8 hours
    const dropsPerMinute = (totalVolume8hrs * 20) / (8 * 60); // 1 ml = 20 drops, 8 hours = 480 minutes

    const resultsArray: any = [
      <>
        <Text key="totalVolume24" style={styles.resultHeader}>
          Total Volume for 24 hrs:
        </Text>
        <Text key="totalVolume24Value" style={styles.resultValue}>
          {totalMF.toFixed(2)} ml
        </Text>

        <Text key="normalSaline24" style={styles.resultDetail}>
          {Va.toFixed(2)} ml of Normal Saline and
        </Text>
        <Text key="Dpercent24" style={styles.resultDetail}>
          <Text style={styles.boldText}>
            {Vb.toFixed(2)} ml of D{x}% over 24 hrs
          </Text>
        </Text>
        <Text key="highLowConc24" style={styles.resultDetail}>
          ({Va24.toFixed(2)} ml of {highConcLabel} and {Vb24.toFixed(2)} ml of {lowConcLabel})
        </Text>

        <Text key="totalVolume8" style={styles.resultHeader}>
          Total Volume for 8 hrs:
        </Text>
        <Text key="totalVolume8Value" style={styles.resultValue}>
          {totalVolume8hrs.toFixed(2)} ml
        </Text>

        <Text key="normalSaline8" style={styles.resultDetail}>
          {(Va / 3).toFixed(2)} ml of Normal Saline and
        </Text>
        <Text key="Dpercent8" style={styles.resultDetail}>
          <Text style={styles.boldText}>
            {(Vb / 3).toFixed(2)} ml of D{x}% over 8 hrs
          </Text>
        </Text>
        <Text key="highLowConc8" style={styles.resultDetail}>
          ({Va8.toFixed(2)} ml of {highConcLabel} and {Vb8.toFixed(2)} ml of {lowConcLabel})
        </Text>

        <Text key="dropsPerMinute" style={styles.resultDetail}>
          Rate: {dropsPerMinute.toFixed(2)} drops per minute
        </Text>

      </>
    ];

    // Set the result as an array of Text components
    setResult(resultsArray);
  };

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        <Text style={styles.title}>Maintenance Fluid Calculator</Text>
        <Text style={styles.note}>
          * This calculator uses Hollyday-Segar's Formula in maintenance fluid calculations.
        </Text>
        <Text style={styles.note}>
          * Entering only the patient's weight only will D10 fluid prepared from D40 and Normal Saline.
        </Text>
        <Text style={styles.subNote}>
          By defalt:
        </Text>
        <Text style={styles.subNote}>
          The highest concentration is set in 40% (D40).
        </Text>
        <Text style={styles.subNote}>
          The lowest concentration is set in 0% (Normal Saline).
        </Text>
        <Text style={styles.subNote}>
          The desired concentration is set in 10% (D10).
        </Text>


        <Card style={styles.card}>
          <Card.Content>
            <TextInput
              label="Patient Weight (kg)"
              value={weight}
              onChangeText={setWeight}
              keyboardType="numeric"
              style={styles.input}
            />
            <TextInput
              label="Highest Concentration (D%)"
              value={highConc}
              onChangeText={setHighConc}
              keyboardType="numeric"
              style={styles.input}
            />
            <TextInput
              label="Lowest Concentration (D%)"
              value={lowConc}
              onChangeText={setLowConc}
              keyboardType="numeric"
              style={styles.input}
            />
            <TextInput
              label="Desired Concentration (D%)"
              value={desiredConc}
              onChangeText={setDesiredConc}
              keyboardType="numeric"
              style={styles.input}
            />

            <Button mode="contained" onPress={handleCalculate} style={styles.button}>
              Calculate
            </Button>

            {/* Display results */}
            {result.length > 0 && (
              <View style={styles.resultContainer}>
                {result}
              </View>
            )}
          </Card.Content>
        </Card>
      </ScrollView>
    </View>
  );
};

export default MaintenanceFluidCalculator;
