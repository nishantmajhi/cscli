/* Course: CSC484 Mobile Application Development
 * Lab: View pager and tab layout - swipeable pages (ViewPager2 + FragmentStateAdapter)
 * linked to a Material TabLayout with TabLayoutMediator; each page is a Fragment whose
 * layout is xml/android_view_pager_tabs_page.xml.
 * Android Studio: copy both layouts (android_view_pager_tabs_layout.xml, ..._page.xml) to
 * res/layout/; needs androidx.viewpager2, com.google.android.material and AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.appcompat.app.AppCompatActivity;
import androidx.fragment.app.Fragment;
import androidx.viewpager2.adapter.FragmentStateAdapter;
import androidx.viewpager2.widget.ViewPager2;
import com.google.android.material.tabs.TabLayout;
import com.google.android.material.tabs.TabLayoutMediator;

public class android_view_pager_tabs extends AppCompatActivity {
    static final String[] TITLES = {"Chats", "Status", "Calls"};

    // One page. Fragments need a public no-argument constructor; data goes in arguments.
    public static class PageFragment extends Fragment {
        static PageFragment newInstance(String title) {
            PageFragment f = new PageFragment();
            Bundle args = new Bundle();
            args.putString("title", title);
            f.setArguments(args);
            return f;
        }

        @Nullable
        @Override
        public View onCreateView(@NonNull LayoutInflater inflater, @Nullable ViewGroup container,
                                 @Nullable Bundle savedInstanceState) {
            View v = inflater.inflate(R.layout.android_view_pager_tabs_page, container, false);
            String title = requireArguments().getString("title");
            ((TextView) v.findViewById(R.id.tv_page_title)).setText(title);
            ((TextView) v.findViewById(R.id.tv_page_body)).setText("Content of the " + title + " tab. Swipe left or right.");
            return v;
        }
    }

    // Supplies a fragment for each position
    static class PagesAdapter extends FragmentStateAdapter {
        PagesAdapter(AppCompatActivity activity) { super(activity); }

        @NonNull
        @Override
        public Fragment createFragment(int position) { return PageFragment.newInstance(TITLES[position]); }

        @Override
        public int getItemCount() { return TITLES.length; }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_view_pager_tabs_layout);
        ViewPager2 pager = findViewById(R.id.view_pager);
        TabLayout tabs = findViewById(R.id.tab_layout);
        pager.setAdapter(new PagesAdapter(this));
        // Keep tabs and pages in sync: tapping a tab swipes, swiping selects the tab
        new TabLayoutMediator(tabs, pager, (tab, position) -> tab.setText(TITLES[position])).attach();
    }
}
