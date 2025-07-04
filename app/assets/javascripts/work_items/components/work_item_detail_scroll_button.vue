<template>
  <div v-if="showButtons" class="scrollContainer" ref="scrollButtonsContainer">
    <gl-button
      id="scrollToTopBtn"
      @click="scrollToTop"
      @mouseenter="handleMouseEnterTop"
      @mouseleave="handleMouseLeaveTop"
      aria-label="Scroll to top"

    >
      ↑
    </gl-button>

    <div class="scrollText">Scroll</div>

    <gl-button
      id="scrollToBottomBtn"
      @click="scrollToBottom"
      @mouseenter="handleMouseEnterBottom"
      @mouseleave="handleMouseLeaveBottom"
      aria-label="Scroll to bottom"

    >
      ↓
    </gl-button>
  </div>
</template>

<script>
import { GlButton } from '@gitlab/ui';

export default {
  name: 'ScrollButton',
  components: {
    GlButton,
  },
  data() {
    return {
      isScrolling: false,
      isHoveringTop: false,
      isHoveringBottom: false,
      showButtons: false,
      scrollTimeout: null,
    };
  },
  methods: {
    scrollToTop() {
      window.scrollTo({ top: 0, behavior: 'smooth' });
      this.showButtons = true;
      localStorage.setItem('scrollButtonsVisible', 'true');
    },
    scrollToBottom() {
      window.scrollTo({ top: document.body.scrollHeight, behavior: 'smooth' });
      this.showButtons = true;
      localStorage.setItem('scrollButtonsVisible', 'true');
    },
    handleScroll() {
      if (!this.showButtons) {
        this.showButtons = true;
      }

      clearTimeout(this.scrollTimeout);

      this.scrollTimeout = setTimeout(() => {
        if (!this.isHoveringTop && !this.isHoveringBottom) {
          this.showButtons = false;
          localStorage.removeItem('scrollButtonsVisible');
        }
      }, 1300);
    },
    handleMouseEnterTop() {
      this.isHoveringTop = true;
      this.showButtons = true;
      localStorage.setItem('scrollButtonsVisible', 'true');
    },
    handleMouseLeaveTop() {
      this.isHoveringTop = false;
      this.handleScroll();
    },
    handleMouseEnterBottom() {
      this.isHoveringBottom = true;
      this.showButtons = true;
      localStorage.setItem('scrollButtonsVisible', 'true');
    },
    handleMouseLeaveBottom() {
      this.isHoveringBottom = false;
      this.handleScroll();
    },
    handleDocumentClick(event) {
      if (this.$refs.scrollButtonsContainer && !this.$refs.scrollButtonsContainer.contains(event.target)) {
        this.showButtons = false;
        localStorage.removeItem('scrollButtonsVisible');
      }
    },
  },
  mounted() {
    const storedVisibility = localStorage.getItem('scrollButtonsVisible');
    if (storedVisibility === 'true') {
      this.showButtons = true;
    }
    window.addEventListener('scroll', this.handleScroll);
    document.addEventListener('click', this.handleDocumentClick);
  },
  destroyed() {
    window.removeEventListener('scroll', this.handleScroll);
    document.removeEventListener('click', this.handleDocumentClick);
  },
};
</script>

<style scoped>
.scrollContainer {
  position: fixed;
  bottom: 20px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1px;
  z-index: 1000;
}

.scrollText {
  font-size: 12px;
  color: black;
}

#scrollToTopBtn,
#scrollToBottomBtn {
  border-radius: 50%;
  width: 40px;
  height: 40px;
  display: flex;
  justify-content: center;
  align-items: center;
  padding: 0;
  background-color: white;
  color: black;
  font-size: 18px;
  border: 2px solid white;
  text-align: center;
}

#scrollToTopBtn:active,
#scrollToBottomBtn:active {
  background-color: white;
  color: black;
  border: 2px solid white;
}

#scrollToTopBtn:hover,
#scrollToBottomBtn:hover {
  background-color: white;
  color: black;
  border: 2px solid white;
}

#scrollToTopBtn:focus,
#scrollToBottomBtn:focus {
  outline: none;
  box-shadow: none;
}
</style>
