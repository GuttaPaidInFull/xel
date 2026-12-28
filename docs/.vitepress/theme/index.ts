import DefaultTheme from 'vitepress/theme'
import Animations from './Animations.vue'
import Blips from './Blips.vue'
import './style.css'

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component('Animations', Animations)
    app.component('Blips', Blips)
  },
}
