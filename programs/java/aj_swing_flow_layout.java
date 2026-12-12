/* Course: CSC409 Advanced Java Programming
 * Unit 2: Layout Management - FlowLayout
 * Components flow left to right and wrap to the next row; alignment and gaps can be
 * set. Resize the window to watch the buttons wrap; the combo box changes alignment.
 * Run: java aj_swing_flow_layout.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;

class aj_swing_flow_layout extends JFrame {
    aj_swing_flow_layout() {
        super("FlowLayout");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        FlowLayout flow = new FlowLayout(FlowLayout.CENTER, 10, 15);   // alignment, hgap, vgap
        JPanel panel = new JPanel(flow);
        for (int i = 1; i <= 8; i++) {
            panel.add(new JButton("Button " + i));
        }
        JComboBox<String> align = new JComboBox<>(new String[] {"CENTER", "LEFT", "RIGHT"});
        align.addActionListener(e -> {
            int[] values = {FlowLayout.CENTER, FlowLayout.LEFT, FlowLayout.RIGHT};
            flow.setAlignment(values[align.getSelectedIndex()]);
            panel.revalidate();                          // ask the layout manager to lay out again
        });
        add(align, BorderLayout.NORTH);
        add(panel, BorderLayout.CENTER);
        setSize(420, 220);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_flow_layout().setVisible(true));
    }
}
