import 'package:data_drift/features/forms/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecordsScreen extends ConsumerWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formsAsyncValue = ref.watch(formsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Records Screen'),
      ),
      body: formsAsyncValue.when(
        data: (forms) {
          if (forms.isEmpty) {
            return const Center(child: Text('No forms submitted yet.'));
          }

          return ListView.builder(
            itemCount: forms.length,
            itemBuilder: (context, index) {
              final form = forms[index];
              return ListTile(
                title: Text('Department: ${form.department}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Field 1: ${form.field1}'),
                    Text('Field 2: ${form.field2}'),
                    Text('Timestamp: ${form.timestamp}'),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
