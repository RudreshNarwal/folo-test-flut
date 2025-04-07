import 'package:flutter/material.dart';

// Define enum for payment options (can be outside the class)
enum PaymentOption { dtbBank, mpesa, airtelMoney }

class EnterAmountPage extends StatefulWidget {
  // Parameters to potentially pass contact info
  final String name;
  final String phoneNumber;
  final bool isVerified;

  const EnterAmountPage({
    super.key, // Use super parameter key
    this.name = "Rudresh Narwal", // Default values from screenshot
    this.phoneNumber = "+245 730287656",
    this.isVerified = true
  });

  @override
  State<EnterAmountPage> createState() => _EnterAmountPageState();
}

class _EnterAmountPageState extends State<EnterAmountPage> {
  // State variable to hold the amount, could be controlled by a numpad later
  String _amount = "10";
  // Controller for the message input field
  final TextEditingController _messageController = TextEditingController();
  // State variable for the selected payment option in the bottom sheet
  PaymentOption? _selectedPaymentOption = PaymentOption.mpesa; // Default selection
  // Define payment fee
  final double _paymentFee = 1.25;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    // Access theme data for Material 3 styling
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      // Use Material 3 AppBar styling
      appBar: AppBar(
        surfaceTintColor: Colors.transparent, // Common in MD3 for clean look
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min, // Prevent Row from taking full width
              children: [
                Text(
                  widget.name,
                  style: textTheme.titleMedium, // Appropriate size for name
                ),
                if (widget.isVerified) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.verified,
                    color: colorScheme.primary, // Use theme's primary color
                    size: 18, // Adjust size as needed
                  ),
                ]
              ],
            ),
            Text(
              widget.phoneNumber,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant, // Slightly muted color for phone
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // Add overflow menu actions here
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Menu button pressed")),
              );
            },
          ),
        ],
      ),
      body: Padding(
        // Add padding around the body content
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          children: [
            // Spacer pushes the amount entry towards the vertical center
            const Spacer(),

            // Amount Display Area (using InkWell for tap interaction)
            InkWell(
              onTap: _editAmount, // Call function to handle editing
              borderRadius: BorderRadius.circular(20), // Make tap area rounded
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0), // Add padding for tap area
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    // Default style inherited from theme
                    style: textTheme.displaySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    children: <TextSpan>[
                      const TextSpan(
                        text: 'Ksh ', // Currency symbol/code
                        // Slightly smaller/less prominent than amount
                        style: TextStyle(fontWeight: FontWeight.normal, fontSize: 40),
                      ),
                      TextSpan(
                        text: _amount, // The amount value from state
                        style: textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold, // Bold weight for amount
                          color: colorScheme.onSurface, // Primary text color for amount
                          fontSize: 80, // Make amount very large
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24), // Space between amount and message field

            // --- Add Message TextField ---
            TextField(
              controller: _messageController, // Use the controller
              keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                // Use labelText which floats when focused/filled
                labelText: 'Add Message',
                labelStyle: TextStyle(
                    color: Colors.blue.shade700?.withOpacity(0.9)), // Style label text color

                filled: true, // Enable the background fill color
                fillColor: Colors.blue.shade50.withOpacity(0.8), // Very light blue fill

                // Define the border style - No border line
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.0), // Rounded corners
                  borderSide: BorderSide.none, // No outline border
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  borderSide: BorderSide.none, // No border when focused
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  borderSide: BorderSide.none, // No border when enabled
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14), // Internal padding
              ),
              onChanged: (value) {
                // Optional: Handle text changes
              },
            ),
            // --- End of TextField Section ---

            // Spacer pushes the Pay button to the bottom
            const Spacer(),

            // Pay Now Button (Using FilledButton style)
            SizedBox(
              width: double.infinity, // Make button stretch full width
              child: FilledButton.icon(
                icon: const Icon(Icons.payment_outlined), // Payment icon
                label: const Text('Pay now'),
                // --- Updated onPressed to show bottom sheet ---
                onPressed: _showPaymentOptionsBottomSheet,
                // --- End of update ---
                style: FilledButton.styleFrom(
                  // Use theme's primary colors (usually matches the blue)
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14), // Make button tall
                  textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            // Add some padding below the button if needed, often handled by Scaffold/SafeArea
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // Placeholder method for handling amount editing
  void _editAmount() {
    // In a real app, this would likely show a numpad dialog
    setState(() {
      int currentAmount = int.tryParse(_amount) ?? 0;
      currentAmount = (currentAmount == 10) ? 50 : (currentAmount == 50) ? 100 : 10;
      _amount = currentAmount.toString();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Amount updated to Ksh $_amount (Tap again to change)"), duration: const Duration(seconds: 1)),
    );
  }

  // --- Method to show the bottom sheet ---
  void _showPaymentOptionsBottomSheet() {
    // Ensure context is still valid before showing sheet
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows sheet to take more height
      shape: const RoundedRectangleBorder( // Rounded top corners for MD3 feel
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      // Use theme's surface color for background
      backgroundColor: Theme.of(context).colorScheme.surface,
      // showDragHandle: true, // Optional: Use built-in drag handle if desired
      builder: (context) {
        // Use StatefulBuilder to manage state limited to the bottom sheet content
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter sheetSetState) {
            // Call the private builder method, passing the sheet's specific setState
            return _buildPaymentOptionsSheetContent(context, sheetSetState);
          },
        );
      },
    );
  }
  // --- End of bottom sheet method ---


  // --- Private method to build the content of the bottom sheet ---
  Widget _buildPaymentOptionsSheetContent(BuildContext context, StateSetter sheetSetState) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Calculate total amount inside the builder, using the current state _amount
    double amountValue = double.tryParse(_amount) ?? 0.0;
    double totalAmount = amountValue + _paymentFee;

    // Helper function nested inside the builder to create styled ListTiles
    Widget buildPaymentOptionTile({
      required PaymentOption value,
      required String title,
      required Widget leadingIcon,
    }) {
      final bool isSelected = _selectedPaymentOption == value; // Check against main state variable

      return ListTile(
        leading: leadingIcon,
        title: Text(title),
        selected: isSelected,
        selectedTileColor: colorScheme.primaryContainer.withOpacity(0.3),
        selectedColor: colorScheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        trailing: isSelected
            ? Icon(Icons.check_circle, color: colorScheme.primary)
            : null,
        onTap: () {
          // Use the sheetSetState provided by StatefulBuilder
          // This updates the visual selection within the sheet AND
          // updates the main state variable _selectedPaymentOption
          sheetSetState(() {
            _selectedPaymentOption = value;
          });
        },
      );
    } // End of nested helper function

    // Return the sheet content structure
    return Padding(
      padding: EdgeInsets.only(
        top: 8.0, // Space for drag handle area
        left: 16.0,
        right: 16.0,
        bottom: MediaQuery.of(context).padding.bottom + 16.0, // Padding below button + safe area
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Manual Drag Handle (alternative to showDragHandle: true)
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: theme.dividerColor.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0), // Padding for title
            child: Text(
              "Select Rudresh's Account to Top Up",
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          // Payment Options List using the helper
          buildPaymentOptionTile(
            value: PaymentOption.dtbBank,
            title: "DTB Bank",
            leadingIcon: CircleAvatar(
              backgroundColor: Colors.red.shade100,
              child: Text("DTB", style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 8),
          buildPaymentOptionTile(
            value: PaymentOption.mpesa,
            title: "M pesa",
            leadingIcon: CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
              child: const Text("A", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 8),
          buildPaymentOptionTile(
            value: PaymentOption.airtelMoney,
            title: "Airtel Money",
            leadingIcon: CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
              child: const Text("A", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),

          // Fee Information
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Including a Ksh${_paymentFee.toStringAsFixed(2)} fee",
                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.info_outline,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Divider
          const Divider(),
          const SizedBox(height: 8),

          // Final Action Button
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.check_circle_outline), // Using a filled check icon
              label: Text('Pay Securely Ksh ${totalAmount.toStringAsFixed(2)}'),
              // Disable button if no option is selected
              onPressed: _selectedPaymentOption == null ? null : () {
                // Access the selected option directly from the state
                final selectedOptionName = _selectedPaymentOption.toString().split('.').last;
                Navigator.pop(context); // Close bottom sheet first
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Initiating payment of Ksh $totalAmount via $selectedOptionName...")),
                );
                // Add actual payment logic here
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
// --- End of private builder method ---


}
