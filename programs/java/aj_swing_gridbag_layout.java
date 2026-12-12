/* Course: CSC409 Advanced Java Programming
 * Unit 2: Layout Management - GridBagLayout
 * A form laid out with GridBagConstraints: gridx/gridy, gridwidth/gridheight, weightx,
 * fill, anchor and insets. The fields stretch horizontally; the address spans 2 rows.
 * Run: java aj_swing_gridbag_layout.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;

class aj_swing_gridbag_layout extends JFrame {
    aj_swing_gridbag_layout() {
        super("GridBagLayout Form");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        JPanel p = new JPanel(new GridBagLayout());
        GridBagConstraints c = new GridBagConstraints();
        c.insets = new Insets(4, 4, 4, 4);                // padding around each cell

        // Column 0: labels, anchored to the right (EAST)
        c.anchor = GridBagConstraints.EAST;
        c.gridx = 0;
        c.gridy = 0;
        p.add(new JLabel("Name:"), c);
        c.gridy = 1;
        p.add(new JLabel("Email:"), c);
        c.gridy = 2;
        c.anchor = GridBagConstraints.NORTHEAST;
        p.add(new JLabel("Address:"), c);

        // Column 1: fields take the extra width (weightx) and fill horizontally
        c.gridx = 1;
        c.gridy = 0;
        c.weightx = 1.0;
        c.fill = GridBagConstraints.HORIZONTAL;
        c.anchor = GridBagConstraints.WEST;
        p.add(new JTextField(15), c);
        c.gridy = 1;
        p.add(new JTextField(15), c);
        c.gridy = 2;
        c.gridheight = 2;                                 // the address area spans two rows
        c.weighty = 1.0;
        c.fill = GridBagConstraints.BOTH;
        p.add(new JScrollPane(new JTextArea(3, 15)), c);

        // Row 4: buttons spanning both columns, centred
        JPanel buttons = new JPanel();
        buttons.add(new JButton("Save"));
        buttons.add(new JButton("Cancel"));
        c.gridx = 0;
        c.gridy = 4;
        c.gridwidth = 2;
        c.gridheight = 1;
        c.weighty = 0;
        c.fill = GridBagConstraints.NONE;
        c.anchor = GridBagConstraints.CENTER;
        p.add(buttons, c);

        add(p);
        setSize(380, 260);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_gridbag_layout().setVisible(true));
    }
}
