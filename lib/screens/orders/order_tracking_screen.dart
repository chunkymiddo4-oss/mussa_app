import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    const pink = Color(0xFFE8325A);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        title: const Text('Track Order', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: pink,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        // Kusikiliza mabadiliko ya oda hii moja kwa moja (Live)
        stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: pink));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Order not found!'));
          }

          final orderData = snapshot.data!.data() as Map<String, dynamic>;
          final currentStatus = orderData['status'] ?? 'Pending';
          final orderNo = orderData['order_number'] ?? '#ORD';

          // Hatua zetu nne (4) za oda
          final steps = ['Pending', 'Processing', 'Completed', 'Canceled'];
          
          // Kama oda imefutwa (Canceled), tutashughulikia tofauti kidogo mbeleni
          int currentStepIndex = steps.indexOf(currentStatus);
          if (currentStepIndex == -1) currentStepIndex = 0; 

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sehemu ya Juu: Muhtasari wa Oda
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order Number: $orderNo', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('Status: ${currentStatus.toUpperCase()}', 
                          style: TextStyle(color: currentStatus == 'Canceled' ? Colors.red : pink, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                const Text('Delivery Progress', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                // Kama oda imefutwa, onyesha ujumbe wa wazi
                if (currentStatus == 'Canceled')
                  _buildCanceledView()
                else
                  // Vinginevyo, jenga ule mstari wa muda wa Live (Timeline)
                  Column(
                    children: [
                      _buildTrackingStep(
                        title: 'Order Placed',
                        subtitle: 'We have received your cake order.',
                        isActive: currentStepIndex >= 0,
                        isLast: false,
                        icon: Icons.receipt_long,
                      ),
                      _buildTrackingStep(
                        title: 'Baking & Decorating',
                        subtitle: 'Mussa Cake kitchen is preparing your cake.',
                        isActive: currentStepIndex >= 1,
                        isLast: false,
                        icon: Icons.cake,
                      ),
                      _buildTrackingStep(
                        title: 'Out for Delivery / Ready',
                        subtitle: 'Your cake is on its way to your location.',
                        isActive: currentStepIndex >= 2,
                        isLast: true,
                        icon: Icons.delivery_dining,
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Widget inayochora kila hatua (Mstari na Duara)
  Widget _buildTrackingStep({
    required String title,
    required String subtitle,
    required bool isActive,
    required bool isLast,
    required IconData icon,
  }) {
    final activeColor = const Color(0xFFE8325A);
    final inactiveColor = Colors.grey.shade300;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kushoto: Mstari na Duara chenye Icon
        Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isActive ? activeColor : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: isActive ? activeColor : inactiveColor, width: 2),
              ),
              child: Icon(icon, color: isActive ? Colors.white : inactiveColor, size: 20),
            ),
            if (!isLast)
              Container(
                width: 3,
                height: 60, // Urefu wa mstari kati ya hatua na hatua
                color: isActive ? activeColor : inactiveColor,
              ),
          ],
        ),
        const SizedBox(width: 16),
        // Kulia: Maandishi ya Hatua
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isActive ? Colors.black87 : Colors.grey)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(fontSize: 12, color: isActive ? Colors.black54 : Colors.grey.shade400)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCanceledView() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const Icon(Icons.cancel, color: Colors.red, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: const Text(
              'This order has been canceled. Please contact Mussa Cake customer care for support.',
              style: TextStyle(color: Colors.red, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}