/* Course: CSC409 Advanced Java Programming
 * Unit 2: Tables - JTable with a DefaultTableModel
 * Shows student records, sorts by clicking a column header (row sorter), adds rows
 * from text fields, deletes the selected row and reports the selection.
 * Run: java aj_swing_table.java   (opens a window)
 */
import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;

class aj_swing_table extends JFrame {
    aj_swing_table() {
        super("JTable Demo");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        String[] columns = {"Roll", "Name", "Marks"};
        Object[][] rows = {{1, "Asha", 78}, {2, "Bikash", 65}, {3, "Chandra", 91}, {4, "Dipa", 84}};

        // The model holds the data; getColumnClass makes numbers sort numerically
        DefaultTableModel model = new DefaultTableModel(rows, columns) {
            @Override
            public Class<?> getColumnClass(int col) { return col == 1 ? String.class : Integer.class; }

            @Override
            public boolean isCellEditable(int row, int col) { return col != 0; }   // roll is fixed
        };
        JTable table = new JTable(model);
        table.setAutoCreateRowSorter(true);                    // click headers to sort
        table.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);

        JLabel info = new JLabel(" ");
        table.getSelectionModel().addListSelectionListener(e -> {
            int viewRow = table.getSelectedRow();
            if (!e.getValueIsAdjusting() && viewRow >= 0) {
                int r = table.convertRowIndexToModel(viewRow);  // view index != model index after sorting
                info.setText("Selected: " + model.getValueAt(r, 1) + " (" + model.getValueAt(r, 2) + ")");
            }
        });

        JTextField name = new JTextField(8);
        JTextField marks = new JTextField(4);
        JButton add = new JButton("Add");
        add.addActionListener(e -> {
            try {
                model.addRow(new Object[] {model.getRowCount() + 1, name.getText(),
                        Integer.parseInt(marks.getText().trim())});
                name.setText("");
                marks.setText("");
            } catch (NumberFormatException ex) {
                info.setText("Marks must be a number");
            }
        });
        JButton delete = new JButton("Delete selected");
        delete.addActionListener(e -> {
            int viewRow = table.getSelectedRow();
            if (viewRow >= 0) {
                model.removeRow(table.convertRowIndexToModel(viewRow));
            }
        });

        JPanel controls = new JPanel();
        controls.add(new JLabel("Name"));
        controls.add(name);
        controls.add(new JLabel("Marks"));
        controls.add(marks);
        controls.add(add);
        controls.add(delete);

        add(new JScrollPane(table), BorderLayout.CENTER);  // the scroll pane shows the header
        add(controls, BorderLayout.NORTH);
        add(info, BorderLayout.SOUTH);
        setSize(540, 260);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_table().setVisible(true));
    }
}
