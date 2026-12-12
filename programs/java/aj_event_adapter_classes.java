/* Course: CSC409 Advanced Java Programming
 * Unit 3: Adapter Classes - MouseAdapter, KeyAdapter and WindowAdapter
 * An adapter implements every method of a listener interface with an empty body, so
 * you override only the events you need (compare with aj_event_mouse.java).
 * Run: java aj_event_adapter_classes.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;
import java.awt.event.KeyAdapter;
import java.awt.event.KeyEvent;
import java.awt.event.MouseAdapter;
import java.awt.event.MouseEvent;
import java.awt.event.WindowAdapter;
import java.awt.event.WindowEvent;

class aj_event_adapter_classes extends JFrame {
    private final JLabel label = new JLabel("Double-click here, or type in the field", SwingConstants.CENTER);
    private int clicks = 0;

    aj_event_adapter_classes() {
        super("Adapter Classes");
        setDefaultCloseOperation(JFrame.DO_NOTHING_ON_CLOSE);   // we decide in windowClosing

        // MouseAdapter: only mouseClicked is overridden
        label.addMouseListener(new MouseAdapter() {
            @Override
            public void mouseClicked(MouseEvent e) {
                if (e.getClickCount() == 2) {
                    clicks++;
                    label.setText("Double clicks: " + clicks);
                }
            }
        });

        // KeyAdapter: only keyReleased is overridden; shows a live character count
        JTextField field = new JTextField();
        JLabel count = new JLabel("0 characters");
        field.addKeyListener(new KeyAdapter() {
            @Override
            public void keyReleased(KeyEvent e) {
                count.setText(field.getText().length() + " characters");
            }
        });

        // WindowAdapter: confirm before closing
        addWindowListener(new WindowAdapter() {
            @Override
            public void windowClosing(WindowEvent e) {
                int answer = JOptionPane.showConfirmDialog(aj_event_adapter_classes.this,
                        "Really quit?", "Exit", JOptionPane.YES_NO_OPTION);
                if (answer == JOptionPane.YES_OPTION) {
                    dispose();
                    System.exit(0);
                }
            }
        });

        JPanel south = new JPanel(new BorderLayout());
        south.add(field, BorderLayout.CENTER);
        south.add(count, BorderLayout.EAST);
        add(label, BorderLayout.CENTER);
        add(south, BorderLayout.SOUTH);
        setSize(380, 180);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_event_adapter_classes().setVisible(true));
    }
}
