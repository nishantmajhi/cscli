/* Course: CSC409 Advanced Java Programming
 * Unit 3: Handling Focus Events, Window Events and Item Events
 * FocusListener highlights the field that has the focus and validates it on focus loss;
 * WindowListener logs window state changes; ItemListener reacts to a check box and a
 * combo box selection. Every event is written to the log area.
 * Run: java aj_event_focus_window_item.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;
import java.awt.event.*;

class aj_event_focus_window_item extends JFrame {
    private final JTextArea log = new JTextArea(8, 40);

    aj_event_focus_window_item() {
        super("Focus, Window and Item Events");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        // Focus events
        JTextField age = new JTextField(10);
        JTextField city = new JTextField(10);
        FocusListener highlighter = new FocusListener() {
            @Override
            public void focusGained(FocusEvent e) {
                e.getComponent().setBackground(Color.YELLOW);
                log("focus gained by " + e.getComponent().getName());
            }

            @Override
            public void focusLost(FocusEvent e) {
                JTextField f = (JTextField) e.getComponent();
                f.setBackground(Color.WHITE);
                if (f == age && !age.getText().matches("\\d{1,3}")) {
                    log("age must be a number (lost focus, temporary=" + e.isTemporary() + ")");
                }
            }
        };
        age.setName("age");
        city.setName("city");
        age.addFocusListener(highlighter);
        city.addFocusListener(highlighter);

        // Item events: a check box and a combo box
        JCheckBox subscribe = new JCheckBox("Subscribe");
        subscribe.addItemListener(e -> log("check box " +
                (e.getStateChange() == ItemEvent.SELECTED ? "SELECTED" : "DESELECTED")));
        JComboBox<String> level = new JComboBox<>(new String[] {"Beginner", "Intermediate", "Expert"});
        level.addItemListener(e -> {
            if (e.getStateChange() == ItemEvent.SELECTED) {        // a change fires DESELECTED then SELECTED
                log("combo box selected " + e.getItem());
            }
        });

        // Window events
        addWindowListener(new WindowListener() {
            @Override public void windowOpened(WindowEvent e)      { log("window opened"); }
            @Override public void windowClosing(WindowEvent e)     { System.out.println("window closing"); }
            @Override public void windowClosed(WindowEvent e)      { System.out.println("window closed"); }
            @Override public void windowIconified(WindowEvent e)   { log("window minimised"); }
            @Override public void windowDeiconified(WindowEvent e) { log("window restored"); }
            @Override public void windowActivated(WindowEvent e)   { log("window activated"); }
            @Override public void windowDeactivated(WindowEvent e) { log("window deactivated"); }
        });

        JPanel form = new JPanel(new GridLayout(0, 2, 5, 5));
        form.add(new JLabel("Age:"));
        form.add(age);
        form.add(new JLabel("City:"));
        form.add(city);
        form.add(subscribe);
        form.add(level);
        log.setEditable(false);
        add(form, BorderLayout.NORTH);
        add(new JScrollPane(log), BorderLayout.CENTER);
        pack();
    }

    private void log(String message) {
        log.append(message + "\n");
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_event_focus_window_item().setVisible(true));
    }
}
