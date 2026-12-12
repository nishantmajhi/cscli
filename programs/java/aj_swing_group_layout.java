/* Course: CSC409 Advanced Java Programming
 * Unit 2: Layout Management - GroupLayout (the layout NetBeans' GUI builder generates)
 * Every component is placed in a horizontal AND a vertical group: sequential groups put
 * components one after another, parallel groups put them side by side (aligned).
 * Run: java aj_swing_group_layout.java   (opens a window)
 */
import javax.swing.*;

class aj_swing_group_layout extends JFrame {
    aj_swing_group_layout() {
        super("GroupLayout Adder");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        JPanel panel = new JPanel();
        GroupLayout layout = new GroupLayout(panel);
        panel.setLayout(layout);
        layout.setAutoCreateGaps(true);
        layout.setAutoCreateContainerGaps(true);

        JLabel l1 = new JLabel("First number:");
        JLabel l2 = new JLabel("Second number:");
        JTextField t1 = new JTextField(10);
        JTextField t2 = new JTextField(10);
        JButton add = new JButton("Add");
        JLabel result = new JLabel("Result: ");
        add.addActionListener(e -> {
            try {
                double sum = Double.parseDouble(t1.getText()) + Double.parseDouble(t2.getText());
                result.setText("Result: " + sum);
            } catch (NumberFormatException ex) {
                result.setText("Result: enter two numbers");
            }
        });

        // Horizontal: a column of labels, then a column of fields
        layout.setHorizontalGroup(layout.createSequentialGroup()
                .addGroup(layout.createParallelGroup(GroupLayout.Alignment.TRAILING)
                        .addComponent(l1).addComponent(l2))
                .addGroup(layout.createParallelGroup(GroupLayout.Alignment.LEADING)
                        .addComponent(t1).addComponent(t2).addComponent(add).addComponent(result)));
        // Vertical: rows, with label and field aligned on the text baseline
        layout.setVerticalGroup(layout.createSequentialGroup()
                .addGroup(layout.createParallelGroup(GroupLayout.Alignment.BASELINE)
                        .addComponent(l1).addComponent(t1))
                .addGroup(layout.createParallelGroup(GroupLayout.Alignment.BASELINE)
                        .addComponent(l2).addComponent(t2))
                .addComponent(add)
                .addComponent(result));

        add(panel);
        pack();
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_group_layout().setVisible(true));
    }
}
