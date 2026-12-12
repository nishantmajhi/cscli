/* Course: CSC409 Advanced Java Programming
 * Unit 2: GUI Controls - check boxes, radio buttons (ButtonGroup), borders, combo boxes, sliders
 * A pizza order form; the price label updates whenever any choice changes.
 * Run: java aj_swing_choice_components.java   (opens a window)
 */
import javax.swing.*;
import javax.swing.border.TitledBorder;
import java.awt.*;

class aj_swing_choice_components extends JFrame {
    private final JRadioButton small = new JRadioButton("Small (Rs 300)", true);
    private final JRadioButton medium = new JRadioButton("Medium (Rs 450)");
    private final JRadioButton large = new JRadioButton("Large (Rs 600)");
    private final JCheckBox cheese = new JCheckBox("Extra cheese (+80)");
    private final JCheckBox olives = new JCheckBox("Olives (+50)");
    private final JComboBox<String> crust = new JComboBox<>(new String[] {"Thin", "Regular", "Stuffed (+100)"});
    private final JSlider quantity = new JSlider(1, 10, 1);
    private final JLabel total = new JLabel();

    aj_swing_choice_components() {
        super("Choice Components");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        // Radio buttons are mutually exclusive only inside a ButtonGroup
        ButtonGroup sizes = new ButtonGroup();
        JPanel sizePanel = new JPanel(new GridLayout(0, 1));
        for (JRadioButton r : new JRadioButton[] {small, medium, large}) {
            sizes.add(r);
            sizePanel.add(r);
            r.addActionListener(e -> update());
        }
        sizePanel.setBorder(BorderFactory.createTitledBorder("Size"));             // titled border

        JPanel toppings = new JPanel(new GridLayout(0, 1));
        toppings.add(cheese);
        toppings.add(olives);
        cheese.addItemListener(e -> update());
        olives.addItemListener(e -> update());
        toppings.setBorder(BorderFactory.createTitledBorder(
                BorderFactory.createEtchedBorder(), "Toppings", TitledBorder.LEFT, TitledBorder.TOP));

        crust.addActionListener(e -> update());
        quantity.setMajorTickSpacing(1);
        quantity.setPaintTicks(true);
        quantity.setPaintLabels(true);
        quantity.addChangeListener(e -> update());                                // ChangeEvent

        JPanel bottom = new JPanel(new GridLayout(0, 1, 4, 4));
        bottom.add(new JLabel("Crust:"));
        bottom.add(crust);
        bottom.add(new JLabel("Quantity:"));
        bottom.add(quantity);
        total.setFont(total.getFont().deriveFont(Font.BOLD, 16f));
        total.setBorder(BorderFactory.createLineBorder(Color.GRAY, 2));             // line border
        bottom.add(total);
        bottom.setBorder(BorderFactory.createEmptyBorder(5, 5, 5, 5));             // empty border

        JPanel top = new JPanel(new GridLayout(1, 2, 5, 5));
        top.add(sizePanel);
        top.add(toppings);
        add(top, BorderLayout.NORTH);
        add(bottom, BorderLayout.CENTER);
        update();
        pack();
    }

    private void update() {
        int price = small.isSelected() ? 300 : medium.isSelected() ? 450 : 600;
        if (cheese.isSelected()) price += 80;
        if (olives.isSelected()) price += 50;
        if (crust.getSelectedIndex() == 2) price += 100;
        int n = quantity.getValue();
        total.setText(" Total: " + n + " x Rs " + price + " = Rs " + (n * price));
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_choice_components().setVisible(true));
    }
}
