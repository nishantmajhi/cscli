/* Course: CSC409 Advanced Java Programming
 * Unit 2: GUI Controls - text fields, password fields, text areas, scroll pane and labels
 * A feedback form: JTextField, JPasswordField, a JTextArea inside a JScrollPane, and
 * labels with mnemonics (Alt+N focuses the name field). Submit shows what was typed.
 * Run: java aj_swing_text_components.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;
import java.util.Arrays;

class aj_swing_text_components extends JFrame {
    aj_swing_text_components() {
        super("Text Components");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        JTextField name = new JTextField(20);
        name.setToolTipText("Your full name");
        JPasswordField pin = new JPasswordField(20);
        pin.setEchoChar('*');                          // character shown instead of input
        JTextArea comments = new JTextArea(6, 20);
        comments.setLineWrap(true);
        comments.setWrapStyleWord(true);
        JScrollPane scroll = new JScrollPane(comments,
                JScrollPane.VERTICAL_SCROLLBAR_AS_NEEDED, JScrollPane.HORIZONTAL_SCROLLBAR_NEVER);

        JLabel nameLabel = new JLabel("Name:");
        nameLabel.setDisplayedMnemonic('N');
        nameLabel.setLabelFor(name);                   // Alt+N moves focus to the field

        JPanel form = new JPanel(new GridLayout(0, 2, 5, 5));
        form.add(nameLabel);
        form.add(name);
        form.add(new JLabel("PIN:"));
        form.add(pin);

        JLabel output = new JLabel(" ");
        output.setForeground(new Color(0, 100, 0));
        JButton submit = new JButton("Submit");
        submit.addActionListener(e -> {
            char[] p = pin.getPassword();              // char[], not String, for passwords
            output.setText("<html>Name: " + name.getText() + "<br>PIN length: " + p.length
                    + "<br>Comment characters: " + comments.getText().length() + "</html>");
            Arrays.fill(p, '0');                       // clear the password from memory
        });

        JPanel center = new JPanel(new BorderLayout(5, 5));
        center.add(new JLabel("Comments:"), BorderLayout.NORTH);
        center.add(scroll, BorderLayout.CENTER);

        JPanel south = new JPanel(new BorderLayout());
        south.add(submit, BorderLayout.NORTH);
        south.add(output, BorderLayout.CENTER);

        JPanel root = new JPanel(new BorderLayout(5, 5));
        root.setBorder(BorderFactory.createEmptyBorder(10, 10, 10, 10));
        root.add(form, BorderLayout.NORTH);
        root.add(center, BorderLayout.CENTER);
        root.add(south, BorderLayout.SOUTH);
        setContentPane(root);
        pack();
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_text_components().setVisible(true));
    }
}
