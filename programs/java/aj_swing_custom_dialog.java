/* Course: CSC409 Advanced Java Programming
 * Unit 2: Creating Dialogs - a custom modal JDialog
 * A login dialog that returns data to its owner frame: the frame waits (modal) until
 * the dialog is hidden, then reads the result from the dialog object.
 * Run: java aj_swing_custom_dialog.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;

class aj_swing_custom_dialog extends JFrame {
    // A reusable dialog class
    static class LoginDialog extends JDialog {
        private final JTextField user = new JTextField(12);
        private final JPasswordField pass = new JPasswordField(12);
        private boolean ok;

        LoginDialog(Frame owner) {
            super(owner, "Login", true);                      // true = modal
            JPanel fields = new JPanel(new GridLayout(2, 2, 5, 5));
            fields.add(new JLabel("User:"));
            fields.add(user);
            fields.add(new JLabel("Password:"));
            fields.add(pass);
            JButton okButton = new JButton("OK");
            JButton cancel = new JButton("Cancel");
            okButton.addActionListener(e -> { ok = pass.getPassword().length > 0; setVisible(false); });
            cancel.addActionListener(e -> { ok = false; setVisible(false); });
            JPanel buttons = new JPanel();
            buttons.add(okButton);
            buttons.add(cancel);
            add(fields, BorderLayout.CENTER);
            add(buttons, BorderLayout.SOUTH);
            getRootPane().setDefaultButton(okButton);         // Enter presses OK
            pack();
            setLocationRelativeTo(owner);
        }

        boolean showDialog() {
            ok = false;
            pass.setText("");
            setVisible(true);                                 // blocks here until hidden (modal)
            return ok;
        }

        String getUser() { return user.getText(); }
    }

    aj_swing_custom_dialog() {
        super("Custom Dialog Demo");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        JLabel status = new JLabel("Not logged in", SwingConstants.CENTER);
        JButton login = new JButton("Login...");
        LoginDialog dialog = new LoginDialog(this);
        login.addActionListener(e -> status.setText(
                dialog.showDialog() ? "Logged in as " + dialog.getUser() : "Login cancelled or empty password"));
        add(login, BorderLayout.NORTH);
        add(status, BorderLayout.CENTER);
        setSize(320, 150);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_custom_dialog().setVisible(true));
    }
}
