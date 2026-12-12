/* Course: CSC409 Advanced Java Programming
 * Unit 3: Event Handling Concept - event source, event object, listener interface,
 * and four ways to write a listener: the frame itself, a member inner class, an
 * anonymous class and a lambda. Uses action commands to tell buttons apart.
 * Run: java aj_event_action_listener.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

class aj_event_action_listener extends JFrame implements ActionListener {
    private final JLabel status = new JLabel("Click a button", SwingConstants.CENTER);
    private final JPanel colorPanel = new JPanel();

    aj_event_action_listener() {
        super("ActionListener styles");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        // 1. The frame implements ActionListener; action commands identify the source
        JButton red = new JButton("Red");
        red.setActionCommand("RED");
        red.addActionListener(this);
        JButton green = new JButton("Green");
        green.setActionCommand("GREEN");
        green.addActionListener(this);

        // 2. A named member inner class (it can use the outer class's fields)
        JButton blue = new JButton("Blue");
        blue.addActionListener(new BlueHandler());

        // 3. An anonymous inner class
        JButton reset = new JButton("Reset");
        reset.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                colorPanel.setBackground(null);
                status.setText("Reset by an anonymous class");
            }
        });

        // 4. A lambda expression (ActionListener has a single abstract method)
        JButton when = new JButton("Event info");
        when.addActionListener(e -> status.setText("Source: " + ((JButton) e.getSource()).getText()
                + ", modifiers: " + e.getModifiers() + ", time: " + e.getWhen()));

        JPanel buttons = new JPanel();
        for (JButton b : new JButton[] {red, green, blue, reset, when}) {
            buttons.add(b);
        }
        add(buttons, BorderLayout.NORTH);
        add(colorPanel, BorderLayout.CENTER);
        add(status, BorderLayout.SOUTH);
        setSize(480, 220);
    }

    @Override
    public void actionPerformed(ActionEvent e) {
        switch (e.getActionCommand()) {
            case "RED":   colorPanel.setBackground(Color.RED); break;
            case "GREEN": colorPanel.setBackground(Color.GREEN); break;
            default:      break;
        }
        status.setText("Handled by the frame, command = " + e.getActionCommand());
    }

    private class BlueHandler implements ActionListener {
        @Override
        public void actionPerformed(ActionEvent e) {
            colorPanel.setBackground(Color.BLUE);
            status.setText("Handled by the inner class BlueHandler");
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_event_action_listener().setVisible(true));
    }
}
