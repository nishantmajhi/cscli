/* Course: CSC484 Mobile Application Development
 * Lab: Introduction to Fragment - a list fragment and a detail fragment in one activity
 * Fragments are added/replaced at run time with FragmentManager transactions (with back
 * stack); the list talks to the activity through a callback interface, and the detail
 * fragment receives data through setArguments(). Fragment life-cycle calls are logged.
 * Android Studio: copy the layouts android_fragment_layout.xml and android_fragment_detail.xml
 * to res/layout/. Needs androidx.fragment (comes with AppCompat); minSdk 24.
 */
package com.example.csit;

import android.content.Context;
import android.os.Bundle;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.ListView;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.appcompat.app.AppCompatActivity;
import androidx.fragment.app.Fragment;

// Callback from the list fragment to its host (a second, non-public type in the same file)
interface OnTopicSelected {
    void onTopicSelected(int index);
}

public class android_fragment extends AppCompatActivity implements OnTopicSelected {
    static final String[] TOPICS = {"Activity", "Fragment", "Intent", "Service", "Broadcast receiver", "Content provider"};
    static final String[] DETAILS = {
        "A single screen with a user interface.",
        "A reusable part of a screen with its own life cycle, hosted by an activity.",
        "A message that requests an action from another component.",
        "Runs long operations in the background without a user interface.",
        "Responds to system-wide broadcast announcements.",
        "Manages shared app data, e.g. contacts, and exposes it to other apps."};

    // List fragment: built in code (a ListView), reports clicks to its host activity
    public static class TopicListFragment extends Fragment {
        private OnTopicSelected callback;

        @Override
        public void onAttach(@NonNull Context context) {
            super.onAttach(context);
            callback = (OnTopicSelected) context;                       // the host must implement it
            Log.d("Fragment", "list onAttach");
        }

        @Nullable
        @Override
        public View onCreateView(@NonNull LayoutInflater inflater, @Nullable ViewGroup container, @Nullable Bundle state) {
            Log.d("Fragment", "list onCreateView");
            ListView list = new ListView(requireContext());
            list.setAdapter(new ArrayAdapter<>(requireContext(), android.R.layout.simple_list_item_1, TOPICS));
            list.setOnItemClickListener((p, v, position, id) -> callback.onTopicSelected(position));
            return list;
        }
    }

    // Detail fragment: inflated from XML, data passed as arguments
    public static class TopicDetailFragment extends Fragment {
        static TopicDetailFragment newInstance(int index) {
            TopicDetailFragment f = new TopicDetailFragment();
            Bundle b = new Bundle();
            b.putInt("index", index);
            f.setArguments(b);
            return f;
        }

        @Nullable
        @Override
        public View onCreateView(@NonNull LayoutInflater inflater, @Nullable ViewGroup container, @Nullable Bundle state) {
            View v = inflater.inflate(R.layout.android_fragment_detail, container, false);
            int i = requireArguments().getInt("index");
            ((TextView) v.findViewById(R.id.tv_detail_title)).setText(TOPICS[i]);
            ((TextView) v.findViewById(R.id.tv_detail_body)).setText(DETAILS[i]);
            return v;
        }

        @Override
        public void onDestroyView() {
            super.onDestroyView();
            Log.d("Fragment", "detail onDestroyView");
        }
    }

    // ----- the host activity -----
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_fragment_layout);
        if (savedInstanceState == null) {                               // not after a rotation
            getSupportFragmentManager().beginTransaction()
                    .add(R.id.fragment_container, new TopicListFragment())
                    .commit();
        }
    }

    // Called by the list fragment: replace it with the detail fragment; Back returns to the list
    @Override
    public void onTopicSelected(int index) {
        getSupportFragmentManager().beginTransaction()
                .replace(R.id.fragment_container, TopicDetailFragment.newInstance(index))
                .addToBackStack("detail")
                .commit();
    }
}
