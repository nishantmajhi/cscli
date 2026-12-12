/* Course: CSC409 Advanced Java Programming
 * Unit 2: Introduction - concept of AWT (heavyweight, platform-drawn components)
 * An AWT Frame with Label, TextField, Button and a WindowAdapter to close it.
 * Compare with aj_swing_first_frame.java (Swing: lightweight, J-prefixed classes).
 * Run: java aj_awt_frame_basics.java   (opens a window)
 */
import java.awt.Button;
import java.awt.FlowLayout;
import java.awt.Frame;
import java.awt.Label;
import java.awt.TextField;
import java.awt.event.WindowAdapter;
import java.awt.event.WindowEvent;

class aj_awt_frame_basics extends Frame {
    private final TextField nameField = new TextField(20);
    private final Label greeting = new Label("Type your name and press Greet");

    aj_awt_frame_basics() {
        super("AWT Frame Demo");
        setLayout(new FlowLayout());          // a Frame uses BorderLayout by default
        add(new Label("Name:"));
        add(nameField);
        Button greet = new Button("Greet");
        add(greet);
        add(greeting);

        greet.addActionListener(e -> greeting.setText("Hello, " + nameField.getText() + "!"));

        // AWT frames do not close by themselves: handle the window-closing event
        addWindowListener(new WindowAdapter() {
            @Override
            public void windowClosing(WindowEvent e) {
                dispose();
                System.exit(0);
            }
        });
        setSize(380, 140);
    }

    public static void main(String[] args) {
        new aj_awt_frame_basics().setVisible(true);
    }
}
