<template>
  <router-link :to="homeRoute" :class="className" v-text="name"></router-link>
</template>

<script>
export default {
  name: "RwvTag", // 标签组件
  props: {
    name: {
      type: String,
      required: true
    },
    className: {
      type: String,
      default: "tag-pill tag-default"
    }
  },
  computed: {
    // 标签路由，点击标签跳转到该标签的文章列表
    homeRoute() {
      return { name: "home-tag", params: { tag: this.name } };
    }
  }
};
</script>