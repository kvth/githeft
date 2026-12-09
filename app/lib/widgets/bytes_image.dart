// An image from bytes, e.g. a file of the notebook. On the web it is shown
// by the browser as an <img>: Flutter's renderer draws decoded images only
// with WebGL and shows nothing in its CPU fallback.
export 'bytes_image_native.dart' if (dart.library.js_interop) 'bytes_image_web.dart';
