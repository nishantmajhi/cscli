/* Course: CSC409 Advanced Java Programming
 * Unit 2: File Choosers and Color Choosers
 * Open a text file with JFileChooser (with a file filter) and show it in a text area,
 * save it back, and pick the background colour with JColorChooser.
 * Run: java aj_swing_file_color_chooser.java   (opens a window)
 */
import javax.swing.*;
import javax.swing.filechooser.FileNameExtensionFilter;
import java.awt.*;
import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;

class aj_swing_file_color_chooser extends JFrame {
    private final JTextArea text = new JTextArea(15, 45);
    private final JFileChooser chooser = new JFileChooser(System.getProperty("user.home"));

    aj_swing_file_color_chooser() {
        super("File and Color Choosers");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        chooser.setFileFilter(new FileNameExtensionFilter("Text and Java files", "txt", "java"));

        JButton open = new JButton("Open...");
        open.addActionListener(e -> {
            if (chooser.showOpenDialog(this) == JFileChooser.APPROVE_OPTION) {
                File f = chooser.getSelectedFile();
                try {
                    text.setText(new String(Files.readAllBytes(f.toPath()), StandardCharsets.UTF_8));
                    setTitle(f.getName());
                } catch (IOException ex) {
                    JOptionPane.showMessageDialog(this, "Cannot read: " + ex.getMessage());
                }
            }
        });

        JButton save = new JButton("Save as...");
        save.addActionListener(e -> {
            if (chooser.showSaveDialog(this) == JFileChooser.APPROVE_OPTION) {
                try {
                    Files.write(chooser.getSelectedFile().toPath(), text.getText().getBytes(StandardCharsets.UTF_8));
                } catch (IOException ex) {
                    JOptionPane.showMessageDialog(this, "Cannot save: " + ex.getMessage());
                }
            }
        });

        JButton color = new JButton("Background colour...");
        color.addActionListener(e -> {
            Color c = JColorChooser.showDialog(this, "Choose background", text.getBackground());
            if (c != null) {                                 // null means Cancel
                text.setBackground(c);
            }
        });

        JPanel top = new JPanel();
        top.add(open);
        top.add(save);
        top.add(color);
        add(top, BorderLayout.NORTH);
        add(new JScrollPane(text), BorderLayout.CENTER);
        pack();
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_file_color_chooser().setVisible(true));
    }
}
