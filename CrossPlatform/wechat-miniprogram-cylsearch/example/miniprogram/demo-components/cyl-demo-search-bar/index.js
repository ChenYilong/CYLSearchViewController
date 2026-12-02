// The search bar demo (iOS CYLSearchBarDemoViewController): CYLSearchBarView with Cancel, a soft shadow and a camera
// accessory inside the field; the label under it shows the text, then "Searched: …" after the Search key.
const { cylDemoText } = require('../../utils/cyl_demo_text');

// A bar item with a badge, drawn by CYLBadge: the tap clears it, as reading the messages would.
const messagesItem = (badgeValue) => ({ style: 'text', title: cylDemoText('demo.searchBar.messages'), badgeValue });

Component({
  properties: {
    inTabBar: { type: Boolean, value: false },
  },
  data: { title: '', placeholder: '', status: '', cameraLabel: '', items: [] },
  lifetimes: {
    attached() {
      this.setData({
        title: cylDemoText('demo.searchBar'),
        items: [messagesItem('3')],
        placeholder: cylDemoText('demo.searchBar.placeholder'),
        cameraLabel: cylDemoText('demo.searchBar.camera'),
        status: cylDemoText('demo.searchBar.text', ''),
      });
    },
  },
  methods: {
    onItemSelect() {
      this.setData({ items: [messagesItem(null)] });
    },
    onTextChange(event) {
      this.setData({ status: cylDemoText('demo.searchBar.text', event.detail.text) });
    },
    onSubmit(event) {
      this.setData({ status: cylDemoText('demo.searchBar.searched', event.detail.text) });
    },
    onCancel() {
      const bar = this.selectComponent('#bar');
      bar.setText('', false);
      bar.hideKeyboard();
      this.setData({ status: cylDemoText('demo.searchBar.text', '') });
    },
  },
});
