import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tender_management/models/location_model.dart';
import 'package:tender_management/providers/location_provider.dart';


class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final _formKey = GlobalKey<FormState>();
  TenderLocation? selectedLocation;

  final stateController = TextEditingController();
  final districtController = TextEditingController();
  final addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LocationProvider>(context, listen: false).loadLocations();
    });
  }

  void resetForm() {
    selectedLocation = null;
    stateController.clear();
    districtController.clear();
    addressController.clear();
  }

  void saveLocation() {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<LocationProvider>(context, listen: false);
    final loc = TenderLocation(
      id: selectedLocation?.id,
      state: stateController.text,
      district: districtController.text,
      address: addressController.text,
    );

    if (selectedLocation != null) {
      provider.updateLocation(loc);
    } else {
      provider.addLocation(loc);
    }

    resetForm();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LocationProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Locations')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: stateController,
                    decoration: const InputDecoration(labelText: 'State'),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    controller: districtController,
                    decoration: const InputDecoration(labelText: 'District'),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText: 'Address'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ElevatedButton(
                          onPressed: saveLocation,
                          child: Text(selectedLocation != null ? 'Update' : 'Add')),
                      const SizedBox(width: 10),
                      OutlinedButton(onPressed: resetForm, child: const Text('Clear')),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            provider.isLoading
                ? const CircularProgressIndicator()
                : Expanded(
                    child: AnimatedList(
                      key: GlobalKey<AnimatedListState>(),
                      initialItemCount: provider.locations.length,
                      itemBuilder: (context, index, animation) {
                        final loc = provider.locations[index];
                        return SizeTransition(
                          sizeFactor: animation,
                          child: Card(
                            elevation: 2,
                            child: ListTile(
                              title: Text('${loc.state}, ${loc.district}'),
                              subtitle: Text(loc.address),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.blue),
                                        onPressed: () {
                                          setState(() {
                                            selectedLocation = loc;
                                            stateController.text = loc.state;
                                            districtController.text = loc.district;
                                            addressController.text = loc.address;
                                          });
                                        }),
                                  ),
                                  MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () async {
                                          final confirmed = await showDialog(
                                              context: context,
                                              builder: (_) => AlertDialog(
                                                    title: const Text('Confirm Delete'),
                                                    content: const Text('Are you sure?'),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () => Navigator.pop(context, false),
                                                          child: const Text('Cancel')),
                                                      TextButton(
                                                          onPressed: () => Navigator.pop(context, true),
                                                          child: const Text('Delete')),
                                                    ],
                                                  ));
                                          if (confirmed == true) {
                                            provider.deleteLocation(loc.id!);
                                          }
                                        }),
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
