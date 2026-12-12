/* Course: CSC409 Advanced Java Programming
 * Unit 2: Option Dialogs - JOptionPane message, confirm, input and option dialogs
 * Each button opens one kind of standard dialog and the result is shown in the window.
 * Run: java aj_swing_option_dialogs.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;

class aj_swing_option_dialogs extends JFrame {
    private final JLabel result = new JLabel("Result appears here", SwingConstants.CENTER);

    aj_swing_option_dialogs() {
        super("JOptionPane Dialogs");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        JPanel buttons = new JPanel(new GridLayout(0, 1, 5, 5));

        JButton message = new JButton("Message dialog");
        message.addActionListener(e -> {
            JOptionPane.showMessageDialog(this, "File saved.", "Information", JOptionPane.INFORMATION_MESSAGE);
            JOptionPane.showMessageDialog(this, "Disk almost full!", "Warning", JOptionPane.WARNING_MESSAGE);
            result.setText("Showed two message dialogs");
        });

        JButton confirm = new JButton("Confirm dialog");
        confirm.addActionListener(e -> {
            int answer = JOptionPane.showConfirmDialog(this, "Save changes?", "Confirm",
                    JOptionPane.YES_NO_CANCEL_OPTION, JOptionPane.QUESTION_MESSAGE);
            String[] names = {"YES", "NO", "CANCEL"};
            result.setText(answer == JOptionPane.CLOSED_OPTION ? "Dialog closed" : "You chose " + names[answer]);
        });

        JButton input = new JButton("Input dialog (text)");
        input.addActionListener(e -> {
            String name = JOptionPane.showInputDialog(this, "Enter your name:");
            result.setText(name == null ? "Cancelled" : "Hello, " + name);
        });

        JButton select = new JButton("Input dialog (list)");
        select.addActionListener(e -> {
            String[] langs = {"Java", "C", "Python", "Haskell"};
            Object choice = JOptionPane.showInputDialog(this, "Favourite language?", "Choose",
                    JOptionPane.QUESTION_MESSAGE, null, langs, langs[0]);
            result.setText("Selected: " + choice);
        });

        JButton option = new JButton("Option dialog (custom buttons)");
        option.addActionListener(e -> {
            Object[] options = {"Retry", "Skip", "Abort"};
            int i = JOptionPane.showOptionDialog(this, "Could not copy file.", "Error",
                    JOptionPane.DEFAULT_OPTION, JOptionPane.ERROR_MESSAGE, null, options, options[0]);
            result.setText(i < 0 ? "Dialog closed" : "Option: " + options[i]);
        });

        for (JButton b : new JButton[] {message, confirm, input, select, option}) {
            buttons.add(b);
        }
        add(buttons, BorderLayout.CENTER);
        add(result, BorderLayout.SOUTH);
        setSize(320, 260);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_option_dialogs().setVisible(true));
    }
}
