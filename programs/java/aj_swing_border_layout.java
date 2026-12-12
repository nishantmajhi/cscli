/* Course: CSC409 Advanced Java Programming
 * Unit 2: Layout Management - BorderLayout
 * Five regions: NORTH, SOUTH, EAST, WEST and CENTER (CENTER takes the extra space).
 * BorderLayout is the default layout of a JFrame's content pane.
 * Run: java aj_swing_border_layout.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;

class aj_swing_border_layout extends JFrame {
    aj_swing_border_layout() {
        super("BorderLayout");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLayout(new BorderLayout(5, 5));                     // horizontal and vertical gaps
        add(new JButton("NORTH (toolbar area)"), BorderLayout.NORTH);
        add(new JButton("SOUTH (status bar area)"), BorderLayout.SOUTH);
        add(new JButton("EAST"), BorderLayout.EAST);
        add(new JButton("WEST"), BorderLayout.WEST);
        JTextArea center = new JTextArea("CENTER grows when the window is resized.");
        add(new JScrollPane(center), BorderLayout.CENTER);
        setSize(450, 250);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_border_layout().setVisible(true));
    }
}
