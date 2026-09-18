import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/fhir/patient.dart';
import '../models/fhir/observation.dart';
import '../models/fhir/condition.dart';

class FhirService {
  final String baseUrl = 'https://fhir.hibir.health/fhir'; // Mock server

  Future<Patient> getPatient(String patientId) async {
    final response = await http.get(Uri.parse('$baseUrl/Patient/$patientId'));

    if (response.statusCode == 200) {
      return Patient.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load patient');
    }
  }

  Future<List<Observation>> getObservations(String patientId) async {
    final response = await http.get(Uri.parse('$baseUrl/Observation?patient=$patientId'));

    if (response.statusCode == 200) {
      final List<dynamic> observationList = json.decode(response.body)['entry'];
      return observationList.map((item) => Observation.fromJson(item['resource'])).toList();
    } else {
      throw Exception('Failed to load observations');
    }
  }

  Future<List<Condition>> getConditions(String patientId) async {
    final response = await http.get(Uri.parse('$baseUrl/Condition?patient=$patientId'));

    if (response.statusCode == 200) {
      final List<dynamic> conditionList = json.decode(response.body)['entry'];
      return conditionList.map((item) => Condition.fromJson(item['resource'])).toList();
    } else {
      throw Exception('Failed to load conditions');
    }
  }
}