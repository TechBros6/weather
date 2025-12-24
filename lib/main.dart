import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(MaterialApp(
  home: WeatherAppPro(),
  debugShowCheckedModeBanner: false,
  theme: ThemeData(brightness: Brightness.dark),
));

class WeatherAppPro extends StatefulWidget {
  @override
  WeatherAppProState createState() => WeatherAppProState();
}

class WeatherAppProState extends State<WeatherAppPro> {
  String city = "Lahore";
  var temp;
  var description;
  var humidity;
  var windSpeed;
  var feelsLike;
  bool isLoading = false;

  Future<void> fetchWeather(String cityName) async {
    setState(() => isLoading = true);
    final String apiKey = "e01c481a2e167aaebeb47fa065832af8";
    final url = "https://api.openweathermap.org/data/2.5/weather?q=$cityName&units=metric&appid=$apiKey";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          temp = data['main']['temp'];
          description = data['weather'][0]['description'];
          humidity = data['main']['humidity'];
          windSpeed = data['wind']['speed'];
          feelsLike = data['main']['feels_like'];
          city = data['name'];
          isLoading = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("City Not Found!")));
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchWeather(city);
  }

  // Professional Tip: Dynamic Background based on Temperature
  List<Color> getBackgroundColors() {
    if (temp == null) return [Colors.blueGrey.shade900, Colors.blueGrey.shade700];
    if (temp > 30) return [Colors.orange.shade900, Colors.deepOrange.shade400]; // Hot
    if (temp < 15) return [Colors.blue.shade900, Colors.indigo.shade400]; // Cold
    return [Colors.blue.shade800, Colors.lightBlue.shade400]; // Normal
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: getBackgroundColors(),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. Search Section
              Padding(
                padding: EdgeInsets.all(20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextField(
                    onSubmitted: (value) => fetchWeather(value),
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search City...",
                      hintStyle: TextStyle(color: Colors.white70),
                      prefixIcon: Icon(Icons.search, color: Colors.white70),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ),

              isLoading
                  ? Expanded(child: Center(child: CircularProgressIndicator(color: Colors.white)))
                  : Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 20),
                      Text(city.toUpperCase(), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w300, letterSpacing: 4, color: Colors.white)),
                      SizedBox(height: 10),
                      Text("${temp?.round() ?? 0}°", style: TextStyle(fontSize: 100, fontWeight: FontWeight.w200, color: Colors.white)),
                      Text(description?.toUpperCase() ?? "", style: TextStyle(fontSize: 16, color: Colors.white70, letterSpacing: 2)),

                      SizedBox(height: 40),

                      // 2. Info Grid (Glassmorphism Cards)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: GridView.count(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          childAspectRatio: 1.5,
                          mainAxisSpacing: 15,
                          crossAxisSpacing: 15,
                          children: [
                            _infoCard("FEELS LIKE", "${feelsLike?.round()}°", Icons.thermostat),
                            _infoCard("HUMIDITY", "$humidity%", Icons.water_drop),
                            _infoCard("WIND", "$windSpeed km/h", Icons.air),
                            _infoCard("VISIBILITY", "10 km", Icons.remove_red_eye),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper Widget for Professional Cards
  Widget _infoCard(String title, String value, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          SizedBox(height: 5),
          Text(title, style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
          SizedBox(height: 2),
          Text(value, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}