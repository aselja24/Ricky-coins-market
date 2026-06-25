import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class TwoTradeSale extends StatefulWidget {
  final Function(int val) onAmountChanged;

  const TwoTradeSale({
    super.key,
    required this.onAmountChanged,
  });

  @override
  State<TwoTradeSale> createState() => _TwoTradeSaleState();
}

class _TwoTradeSaleState extends State<TwoTradeSale> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          const Text("Offer sale:"),
          SizedBox(
            width: 160,
            height: 50,
            child: TextField(
              controller: _controller,
              onChanged: (value) {
                final int val = value.isEmpty ? 0 : int.parse(value);
                widget.onAmountChanged(val);
              },
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: "0",
                contentPadding: EdgeInsets.only(left: 8),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
