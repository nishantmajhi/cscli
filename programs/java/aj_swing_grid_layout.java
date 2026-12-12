/* Course: CSC409 Advanced Java Programming
 * Unit 2: Layout Management - GridLayout
 * A rows x columns grid of equal-sized cells, filled left to right and top to bottom:
 * a telephone keypad.
 * Run: java aj_swing_grid_layout.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;

class aj_swing_grid_layout extends JFrame {
    aj_swing_grid_layout() {
        super("GridLayout Keypad");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        JTextField display = new JTextField();
        display.setEditable(false);
        display.setFont(new Font(Font.MONOSPACED, Font.BOLD, 20));

        JPanel keypad = new JPanel(new GridLayout(4, 3, 5, 5));   // rows, cols, hgap, vgap
        String[] keys = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"};
        for (String k : keys) {
            JButton b = new JButton(k);
            b.addActionListener(e -> display.setText(display.getText() + k));
            keypad.add(b);
        }
        add(display, BorderLayout.NORTH);
        add(keypad, BorderLayout.CENTER);
        setSize(240, 280);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_grid_layout().setVisible(true));
    }
}
