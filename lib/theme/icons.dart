import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Base Phosphor weight for the whole app. Swap to PhosphorIconsBold,
/// PhosphorIconsLight, etc. to restyle every icon at once.
typedef _Base = PhosphorIconsRegular;

/// Every icon the app uses, named by meaning.
class PPIcons {
  PPIcons._();

  // Navigation
  static const IconData house = _Base.house;
  static const IconData sprout = _Base.plant;
  static const IconData scanLine = _Base.scan;
  static const IconData bookOpen = _Base.bookOpen;
  static const IconData userRound = _Base.user;
  static const IconData arrowLeft = _Base.arrowLeft;
  static const IconData arrowRight = _Base.arrowRight;
  static const IconData arrowUpRight = _Base.arrowUpRight;
  static const IconData chevronRight = _Base.caretRight;
  static const IconData chevronDown = _Base.caretDown;
  static const IconData chevronUp = _Base.caretUp;
  static const IconData ellipsisVertical = _Base.dotsThreeVertical;
  static const IconData search = _Base.magnifyingGlass;

  // Actions
  static const IconData plus = _Base.plus;
  static const IconData minus = _Base.minus;
  static const IconData check = _Base.check;
  static const IconData checkBold = PhosphorIconsBold.check;
  static const IconData xBold = PhosphorIconsBold.x;
  static const IconData trash = _Base.trash;
  static const IconData pencil = _Base.pencilSimple;
  static const IconData send = _Base.paperPlaneRight;
  static const IconData forward = _Base.shareFat;
  static const IconData share2 = _Base.shareNetwork;
  static const IconData link2 = _Base.link;
  static const IconData flag = _Base.flag;
  static const IconData refreshCw = _Base.arrowsClockwise;
  static const IconData logOut = _Base.signOut;
  static const IconData ban = _Base.prohibit;
  static const IconData eye = _Base.eye;
  static const IconData eyeOff = _Base.eyeSlash;

  // Status
  static const IconData bell = _Base.bell;
  static const IconData bellRing = _Base.bellRinging;
  static const IconData triangleAlert = _Base.warning;
  static const IconData warningBold = PhosphorIconsBold.warning;
  static const IconData wifiOff = _Base.wifiSlash;
  static const IconData cloudOff = _Base.cloudSlash;
  static const IconData cloudUpload = _Base.cloudArrowUp;
  static const IconData megaphoneOff = _Base.megaphoneSimple;
  static const IconData clock4 = _Base.clock;
  static const IconData calendarCheck = _Base.calendarCheck;
  static const IconData flame = _Base.fire;
  static const IconData trophy = _Base.trophy;
  static const IconData shieldCheck = _Base.shieldCheck;
  static const IconData circleQuestionMark = _Base.question;
  static const IconData lightbulb = _Base.lightbulb;
  static const IconData server = _Base.hardDrives;

  // Plant care
  static const IconData droplets = _Base.drop;
  static const IconData dropletOff = _Base.dropSlash;
  static const IconData sprayCan = _Base.sprayBottle;
  static const IconData rotateCw = _Base.arrowClockwise;
  static const IconData flaskConical = _Base.flask;
  static const IconData shovel = _Base.shovel;
  static const IconData scissors = _Base.scissors;
  static const IconData arrowDownToLine = _Base.arrowLineDown;
  static const IconData ruler = _Base.ruler;
  static const IconData flower2 = _Base.flower;
  static const IconData leaf = _Base.leaf;
  static const IconData stethoscope = _Base.stethoscope;
  static const IconData heartPulse = _Base.heartbeat;
  static const IconData notebookPen = _Base.notebook;

  // Weather
  static const IconData sun = _Base.sun;
  static const IconData sunrise = _Base.sunHorizon;
  static const IconData cloud = _Base.cloud;
  static const IconData cloudSun = _Base.cloudSun;
  static const IconData thermometer = _Base.thermometer;

  // Community
  static const IconData heart = _Base.heart;
  static const IconData heartFilled = PhosphorIconsFill.heart;
  static const IconData messageCircle = _Base.chatCircle;
  static const IconData messagesSquare = _Base.chats;
  static const IconData users = _Base.users;
  static const IconData mail = _Base.envelopeSimple;

  // Media and device
  static const IconData camera = _Base.camera;
  static const IconData cameraOffLight = PhosphorIconsLight.cameraSlash;
  static const IconData images = _Base.images;
  static const IconData imagePlus = _Base.imageSquare;
  static const IconData imageOff = _Base.imageBroken;
  static const IconData smartphone = _Base.deviceMobile;
  static const IconData vibrate = _Base.vibrate;
  static const IconData volume2 = _Base.speakerHigh;
  static const IconData zap = _Base.lightning;
  static const IconData zapOff = _Base.lightningSlash;
  static const IconData mapPin = _Base.mapPin;
  static const IconData mapPinOff = _Base.mapPin;
}

/// The icons forui draws itself (password eye, accordion and select chevrons,
/// ticks, spinners), mapped to the same Phosphor set as the rest of the app.
const ppForuiIcons = FIcons(
  arrowLeft: FIcon(_Base.arrowLeft),
  calendar: FIcon(_Base.calendarBlank),
  check: FIcon(PhosphorIconsBold.check),
  chevronDown: FIcon(_Base.caretDown),
  chevronLeft: FIcon(_Base.caretLeft),
  chevronRight: FIcon(_Base.caretRight),
  chevronUp: FIcon(_Base.caretUp),
  chevronsUpDown: FIcon(_Base.caretUpDown),
  circleAlert: FIcon(_Base.warningCircle),
  clock4: FIcon(_Base.clock),
  ellipsis: FIcon(_Base.dotsThree),
  error: FIcon(_Base.warningCircle),
  eye: FIcon(_Base.eye),
  eyeClosed: FIcon(_Base.eyeSlash),
  gripHorizontal: FIcon(_Base.dotsSixVertical),
  gripVertical: FIcon(_Base.dotsSix),
  loader: FIcon(_Base.spinner),
  loaderCircle: FIcon(_Base.circleNotch),
  loaderPinwheel: FIcon(_Base.spinnerGap),
  search: FIcon(_Base.magnifyingGlass),
  userRound: FIcon(_Base.user),
  x: FIcon(_Base.x),
);
