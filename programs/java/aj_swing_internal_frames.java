/* Course: CSC409 Advanced Java Programming
 * Unit 2: Internal Frames - a multiple document interface (MDI) with JDesktopPane
 * Each "New window" creates a JInternalFrame (resizable, closable, maximizable,
 * iconifiable) inside the main frame; "Cascade" arranges them.
 * Run: java aj_swing_internal_frames.java   (opens a window)
 */
import javax.swing.*;
import java.beans.PropertyVetoException;

class aj_swing_internal_frames extends JFrame {
    private final JDesktopPane desktop = new JDesktopPane();
    private int count = 0;

    aj_swing_internal_frames() {
        super("Internal Frames (MDI)");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        JMenu window = new JMenu("Window");
        JMenuItem newWin = new JMenuItem("New window");
        newWin.addActionListener(e -> createFrame());
        JMenuItem cascade = new JMenuItem("Cascade");
        cascade.addActionListener(e -> cascade());
        window.add(newWin);
        window.add(cascade);
        JMenuBar bar = new JMenuBar();
        bar.add(window);
        setJMenuBar(bar);
        setContentPane(desktop);
        createFrame();
        createFrame();
        setSize(600, 400);
    }

    private void createFrame() {
        count++;
        // arguments: title, resizable, closable, maximizable, iconifiable
        JInternalFrame f = new JInternalFrame("Document " + count, true, true, true, true);
        f.add(new JScrollPane(new JTextArea("Text of document " + count)));
        f.setBounds(30 * count, 30 * count, 250, 150);
        desktop.add(f);
        f.setVisible(true);
        try {
            f.setSelected(true);                           // give it the focus
        } catch (PropertyVetoException ignored) {
            // a listener refused the selection; nothing to do
        }
    }

    private void cascade() {
        int i = 0;
        for (JInternalFrame f : desktop.getAllFrames()) {
            f.setBounds(25 * i, 25 * i, 250, 150);
            i++;
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_internal_frames().setVisible(true));
    }
}
