import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'booking_page.dart';
import 'home_page.dart';

//////////////////////////////////////////////////////////////
// API URL
//////////////////////////////////////////////////////////////

const String localBaseUrl = "http://localhost/final_66713643/php_api/";
const String androidBaseUrl = "http://10.0.2.2/final_66713643/php_api/";

String get baseUrl => Platform.isAndroid ? androidBaseUrl : localBaseUrl;

//////////////////////////////////////////////////////////////
// ROOM LIST PAGE
//////////////////////////////////////////////////////////////

class RoomList extends StatefulWidget {
  final String eq_name;
  const RoomList({super.key, required this.eq_name});

@override
State<RoomList> createState() => _RoomListState();
}

class _RoomListState extends State<RoomList> {

List rooms = [];
List filteredRooms = [];

TextEditingController searchController = TextEditingController();

////////////////////////////////////////////////////////////
// INIT
////////////////////////////////////////////////////////////

@override
void initState() {
super.initState();
fetchRooms();
}

////////////////////////////////////////////////////////////
// FETCH ROOMS
////////////////////////////////////////////////////////////

Future<void> fetchRooms() async {


final response =
    await http.get(Uri.parse("${baseUrl}get_equipment.php"));

if (response.statusCode == 200) {

  setState(() {

    rooms = json.decode(response.body);
    filteredRooms = rooms;

  });

}


}

////////////////////////////////////////////////////////////
// SEARCH ROOM
////////////////////////////////////////////////////////////

void searchRoom(String keyword) {


final results = rooms.where((room) {

  final name =
      room['eq_name'].toString().toLowerCase();

  return name.contains(keyword.toLowerCase());

}).toList();

setState(() {
  filteredRooms = results;
});

}

////////////////////////////////////////////////////////////
// UI
////////////////////////////////////////////////////////////

@override
Widget build(BuildContext context) {

return Scaffold(

  ////////////////////////////////////////////////////////
  // APPBAR
  ////////////////////////////////////////////////////////

  appBar: AppBar(
    title: const Text("ชื่ออุปกรณ์"),
    actions: [ 
      Text(
              "Welcome ${widget.eq_name} :",
              style: const TextStyle(
                fontSize: 20,
              ),
            ),

      IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const HomePage(),
                ),
                (route) => false,
              );
            },
      ),
    ],
  ),

  ////////////////////////////////////////////////////////
  // BODY
  ////////////////////////////////////////////////////////

  body: Column(

    children: [

      //////////////////////////////////////////////////////
      // SEARCH BOX
      //////////////////////////////////////////////////////

      Padding(

        padding: const EdgeInsets.all(10),

        child: TextField(

          controller: searchController,

          decoration: const InputDecoration(
            hintText: "ค้นหาอุปกรณ์...",
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),

          onChanged: searchRoom,

        ),

      ),

      //////////////////////////////////////////////////////
      // ROOM LIST
      //////////////////////////////////////////////////////

      Expanded(

        child: filteredRooms.isEmpty

            ? const Center(child: Text("ไม่พบข้อมูลอุปกรณ์"))

            : ListView.builder(

                itemCount: filteredRooms.length,

                itemBuilder: (context, index) {

                  final room = filteredRooms[index];

                  final imageName = (room['image'] ?? '').toString().trim();
                  final imageUrl = imageName.isNotEmpty
                      ? "${baseUrl}images/${room['image']}"
                      : null;

                  return Card(

                    margin: const EdgeInsets.all(10),
                    elevation: 3,

                    child: ListTile(

                      isThreeLine: true,

                      leading: ClipRRect(

                        borderRadius:
                            BorderRadius.circular(8),

                        child: imageUrl != null
                            ? Image.network(
                                imageUrl,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.meeting_room),
                              )
                            : const Icon(Icons.meeting_room),

                      ),

                      title: Text(

                        room['eq_name'] ?? "",

                        style: const TextStyle(
                            fontWeight: FontWeight.bold),

                      ),

                      subtitle: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Text(
                              "จำนวน: ${room['num']} ชิ้น"),

                          Text(
                              "รายละเอียด: ${room['detail']}"),

                        ],

                      ),
trailing: Wrap(
  direction: Axis.vertical,
  spacing: 2,
  children: [

    ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
    minimumSize: const Size(70, 28),   // ลดจาก 32
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
  ),
  child: const Text("จอง"),
   
    
    
      onPressed: () {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookingPage(
              room : room,
              name : widget.eq_name
              ),
          ),
        );

      },
    ),

  ],
),

   
   
   
   
   
                    ),

                  );

                },

              ),

      ),

    ],

  ),

);


}

}
