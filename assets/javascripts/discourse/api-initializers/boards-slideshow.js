import { apiInitializer } from "discourse/lib/api";
import BoardsSlideshowLauncher from "../components/boards-slideshow-launcher.gjs";

export default apiInitializer((api) => {
  api.renderInOutlet("above-main-container", BoardsSlideshowLauncher);
});
