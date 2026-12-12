/* Course: CSC409 Advanced Java Programming
 * Unit 2: Menus - menu bar, menus, menu items with icons, check box and radio button
 * menu items, pop-up menu, keyboard mnemonics and accelerators, enabling/disabling
 * items, a toolbar and tooltips, all acting on a small text editor.
 * Run: java aj_swing_menus_toolbar.java   (opens a window)
 */
import javax.swing.*;
import javax.swing.event.MenuEvent;
import javax.swing.event.MenuListener;
import java.awt.*;
import java.awt.event.KeyEvent;
import java.awt.image.BufferedImage;

class aj_swing_menus_toolbar extends JFrame {
    private final JTextArea editor = new JTextArea(12, 40);

    // A tiny coloured square icon, so the program needs no image files
    private static Icon square(Color c) {
        BufferedImage img = new BufferedImage(12, 12, BufferedImage.TYPE_INT_ARGB);
        Graphics g = img.getGraphics();
        g.setColor(c);
        g.fillRect(0, 0, 12, 12);
        g.dispose();
        return new ImageIcon(img);
    }

    aj_swing_menus_toolbar() {
        super("Menus and Toolbar");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        int ctrl = Toolkit.getDefaultToolkit().getMenuShortcutKeyMaskEx();   // Ctrl (Cmd on macOS)

        // File menu: mnemonic Alt+F, items with icons and accelerators (Ctrl+N, Ctrl+Q)
        JMenu file = new JMenu("File");
        file.setMnemonic(KeyEvent.VK_F);
        JMenuItem newItem = new JMenuItem("New", square(Color.GREEN));
        newItem.setMnemonic(KeyEvent.VK_N);
        newItem.setAccelerator(KeyStroke.getKeyStroke(KeyEvent.VK_N, ctrl));
        newItem.addActionListener(e -> editor.setText(""));
        JMenuItem exit = new JMenuItem("Exit", square(Color.RED));
        exit.setAccelerator(KeyStroke.getKeyStroke(KeyEvent.VK_Q, ctrl));
        exit.addActionListener(e -> dispose());
        file.add(newItem);
        file.addSeparator();
        file.add(exit);

        // Edit menu: Cut/Copy are enabled only when some text is selected
        JMenu edit = new JMenu("Edit");
        edit.setMnemonic(KeyEvent.VK_E);
        JMenuItem cut = new JMenuItem("Cut");
        cut.addActionListener(e -> editor.cut());
        JMenuItem copy = new JMenuItem("Copy");
        copy.addActionListener(e -> editor.copy());
        JMenuItem paste = new JMenuItem("Paste");
        paste.addActionListener(e -> editor.paste());
        edit.add(cut);
        edit.add(copy);
        edit.add(paste);
        edit.addMenuListener(new MenuListener() {
            @Override
            public void menuSelected(MenuEvent e) {
                boolean selected = editor.getSelectedText() != null;
                cut.setEnabled(selected);                    // enabling / disabling items
                copy.setEnabled(selected);
            }
            @Override public void menuDeselected(MenuEvent e) { }
            @Override public void menuCanceled(MenuEvent e) { }
        });

        // Format menu: a check box item and a group of radio button items
        JMenu format = new JMenu("Format");
        JCheckBoxMenuItem wrap = new JCheckBoxMenuItem("Word wrap");
        wrap.addActionListener(e -> editor.setLineWrap(wrap.isSelected()));
        format.add(wrap);
        format.addSeparator();
        ButtonGroup sizes = new ButtonGroup();
        for (int size : new int[] {12, 16, 20}) {
            JRadioButtonMenuItem item = new JRadioButtonMenuItem(size + " pt", size == 12);
            item.addActionListener(e -> editor.setFont(editor.getFont().deriveFont((float) size)));
            sizes.add(item);
            format.add(item);
        }

        JMenuBar bar = new JMenuBar();
        bar.add(file);
        bar.add(edit);
        bar.add(format);
        setJMenuBar(bar);

        // Toolbar buttons with tooltips
        JToolBar toolbar = new JToolBar("Tools");
        JButton clear = new JButton(square(Color.GREEN));
        clear.setToolTipText("New document (Ctrl+N)");
        clear.addActionListener(e -> editor.setText(""));
        JButton upper = new JButton("ABC");
        upper.setToolTipText("Convert to upper case");
        upper.addActionListener(e -> editor.setText(editor.getText().toUpperCase()));
        toolbar.add(clear);
        toolbar.add(upper);

        // Pop-up (context) menu shown on right click
        JPopupMenu popup = new JPopupMenu();
        JMenuItem selectAll = new JMenuItem("Select all");
        selectAll.addActionListener(e -> editor.selectAll());
        JMenuItem lower = new JMenuItem("To lower case");
        lower.addActionListener(e -> editor.setText(editor.getText().toLowerCase()));
        popup.add(selectAll);
        popup.add(lower);
        editor.setComponentPopupMenu(popup);

        add(toolbar, BorderLayout.NORTH);
        add(new JScrollPane(editor), BorderLayout.CENTER);
        pack();
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_menus_toolbar().setVisible(true));
    }
}
