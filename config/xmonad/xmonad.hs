import XMonad
import Data.Monoid
import System.Exit

import Data.List
import Data.Ord

import XMonad.Util.SpawnOnce

import XMonad.Actions.FloatSnap

-- Dynamic Workspaces
import XMonad.Actions.DynamicProjects

-- Grid select
import XMonad.Actions.GridSelect

import XMonad.Layout.IndependentScreens

import XMonad.Actions.Submap
import XMonad.Actions.DynamicWorkspaces

import XMonad.Hooks.ManageHelpers

import XMonad.Prompt
import XMonad.Prompt.AppLauncher as AL
import XMonad.Prompt.Shell
import XMonad.Prompt.Window
import XMonad.Actions.Search
import XMonad.Prompt.XMonad

--Status Bar
import XMonad.Hooks.StatusBar
import XMonad.Hooks.StatusBar.PP


-- XMobar
import XMonad.Hooks.ManageDocks
import XMonad.Hooks.DynamicLog
import XMonad.Hooks.ManageHelpers
import XMonad.Util.Run

import XMonad.Layout.ToggleLayouts as TL

import XMonad.Hooks.ServerMode

import XMonad.Hooks.InsertPosition

import XMonad.Hooks.EwmhDesktops

import qualified XMonad.Util.Hacks as Hacks
import qualified XMonad.Layout.NoBorders as BO

import qualified XMonad.StackSet as W
import qualified Data.Map        as M

myTerminal      = "alacritty --working-directory ~"

-- Whether focus follows the mouse pointer.
myFocusFollowsMouse :: Bool
myFocusFollowsMouse = True

-- Whether clicking on a window to focus also passes the click to the window
myClickJustFocuses :: Bool
myClickJustFocuses = False

-- Width of the window border in pixels.
--
myBorderWidth   = 2

myModMask       = mod4Mask
altMask         = mod1Mask

myWorkspaces = withScreens 2 ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10"]


-- Border colors for unfocused and focused windows, respectively.
--
--myNormalBorderColor  = "#dddddd"
--myFocusedBorderColor = "#ff0000"

-- myNormalBorderColor  = "#586E75"
-- myFocusedBorderColor = "#93A1A1"

myNormalBorderColor  = "#2e2e2e"
myFocusedBorderColor = "#ff5f6d"

-- myNormalBorderColor  = "#1c1c1c"
-- myFocusedBorderColor = "#ff1e56"

projects :: [Project]
projects =
  [ Project { projectName      = "scratch"
            , projectDirectory = "~/"
            , projectStartHook = Just $ spawn "gimp"
            }
            ]

myXPConfig :: XPConfig
myXPConfig = def {
              position = CenteredAt { xpCenterY = 0.4
                                    , xpWidth = 0.3 }
            , height = 20
            , completionKey = (0, xK_Tab)
            , alwaysHighlight = True
            , historySize = 0
            , maxComplRows = Just 30
            , maxComplColumns = Just 30
            , searchPredicate = isInfixOf

            , font = "xft:caskaydiamono nerd font:pixelsize=16"
            , promptBorderWidth = 1
            , borderColor = "#d81860"
            , bgColor = "#121212"
}

modalmap :: M.Map (KeyMask, KeySym) (X ()) -> X ()
modalmap s = submap $ M.map (\x -> x >> modalmap s) s

------------------------------------------------------------------------
-- Key bindings. Add, modify or remove key bindings here.
--
myKeys conf@(XConfig {XMonad.modMask = modm}) = M.fromList $

    -- launch a terminal
    [ ((modm,               xK_Return), spawn $ XMonad.terminal conf)

    -- launch app menu
    , ((modm, xK_a), shellPrompt myXPConfig)
    , ((modm, xK_d), spawn "~/.config/xmonad/scripts/notification_center.sh")

    -- close focused window
    , ((modm, xK_q     ), kill)

    , ((0, xK_Print    ), spawn "flameshot gui")

    , ((modm, xK_x), submap . M.fromList $
        [
          ((0, xK_s), switchProjectPrompt myXPConfig)
        , ((0, xK_t), shiftToProjectPrompt myXPConfig)
        , ((0, xK_r), renameProjectPrompt myXPConfig)
        , ((0, xK_o), spawnSelected def ["alacritty"])
        --Browser
        , ((0, xK_g), promptSearchBrowser myXPConfig "vivaldi" google)
        , ((0, xK_y), promptSearchBrowser myXPConfig "vivaldi" youtube)

        , ((0, xK_p), shellPrompt def)

        ])
            
    , ((modm, xK_s), windowPrompt myXPConfig Goto allWindows)

    --NOTE: My projects 0 = gimp
    , ((modm, xK_0), switchProject (projects !! 0))

    -- XDotool keys
    , ((controlMask, xK_Up), spawn "sleep 0.2s; xdotool key bar")
    , ((controlMask, xK_Down), spawn "sleep 0.2s; xdotool key backslash")

     -- Rotate through the available layout algorithms
    , ((modm,               xK_space ), sendMessage NextLayout)

    --  Reset the layouts on the current workspace to default
    , ((modm .|. shiftMask, xK_space ), setLayout $ XMonad.layoutHook conf)

    -- Resize viewed windows to the correct size
    , ((modm,               xK_n     ), refresh)

    -- Move focus to the next window
    , ((modm,               xK_Tab   ), windows W.focusDown)

    -- Move focus to the next window
    , ((altMask,               xK_e     ), windows W.focusDown)

    -- Move focus to the previous window
    , ((altMask,               xK_w     ), windows W.focusUp  )

    -- Move focus to the master window
    , ((modm,               xK_m     ), windows W.focusMaster  )

    -- Swap the focused window and the master window
    , ((modm .|. shiftMask,               xK_Return), windows W.swapMaster)

    -- Swap the focused window with the next window
    , ((altMask .|. shiftMask, xK_e     ), windows W.swapDown  )

    -- Swap the focused window with the previous window
    , ((altMask .|. shiftMask, xK_w     ), windows W.swapUp    )

    -- Shrink the master area
    , ((modm,               xK_h     ), sendMessage Shrink)

    -- Expand the master area
    , ((modm,               xK_l     ), sendMessage Expand)

    -- Push window back into tiling
    , ((modm,               xK_t     ), withFocused $ windows . W.sink)

    -- Increment the number of windows in the master area
    , ((modm              , xK_comma ), sendMessage (IncMasterN 1))

    -- Deincrement the number of windows in the master area
    , ((modm              , xK_period), sendMessage (IncMasterN (-1)))


    -- Toggle Xmobar 
    -- , ((modm, xK_b     ), sendMessage(ToggleStruts))

    -- Hide XMobar
    , ((modm, xK_b), spawn "xmonad --restart")
    , ((modm .|. shiftMask, xK_b), spawn "pkill xmobar")

    -- Toggle Fullscreen
    , ((modm, xK_f     ), sendMessage(TL.Toggle "Full"))

    -- Quit xmonad
    , ((modm .|. shiftMask, xK_p     ), io (exitWith ExitSuccess))

    -- Restart xmonad
    , ((modm .|. shiftMask, xK_p     ), spawn "xmonad --recompile; xmonad --restart")
    ]
    ++

    [((m .|. modm, k), windows $ onCurrentScreen f i)
        | (i, k) <- zip (workspaces' conf) [xK_1 .. xK_9]
        , (f, m) <- [(W.greedyView, 0), (W.shift, shiftMask)]]
        ++

    --
    -- mod-{w,e,r}, Switch to physical/Xinerama screens 1, 2, or 3
    -- mod-shift-{w,e,r}, Move client to screen 1, 2, or 3
    --
    -- NOTE: My change to w = 2 and e = 1
    [((m .|. modm, key), screenWorkspace sc >>= flip whenJust (windows . f))
        | (key, sc) <- zip [xK_e, xK_w, xK_r] [0..]
        , (f, m) <- [(W.view, 0), (W.shift, shiftMask)]]


------------------------------------------------------------------------
-- Mouse bindings: default actions bound to mouse events
--
myMouseBindings (XConfig {XMonad.modMask = modm}) = M.fromList $

    -- mod-button1, Set the window to floating mode and move by dragging
    [ ((modm, button1), (\w -> focus w >> mouseMoveWindow w
                                       >> windows W.shiftMaster))

    , ((modm .|. shiftMask, button1), (\w -> focus w >> mouseMoveWindow w >> ifClick (snapMagicResize [L,R,U,D] (Just 100) (Just 100) w)))

    -- mod-button2, Raise the window to the top of the stack
    , ((modm, button2), (\w -> focus w >> windows W.shiftMaster))

    -- mod-button3, Set the window to floating mode and resize by dragging
    , ((modm, button3), (\w -> focus w >> mouseResizeWindow w
                                       >> windows W.shiftMaster))

    -- you may also bind events to the mouse scroll wheel (button4 and button5)
    ]

------------------------------------------------------------------------
-- Layouts:

-- You can specify and transform your layouts by modifying these values.
-- If you change layout bindings be sure to use 'mod-shift-space' after
-- restarting (with 'mod-q') to reset your layout state to the new
-- defaults, as xmonad preserves your old layout settings by default.
--
-- The available layouts.  Note that each layout is separated by |||,
-- which denotes layout choice.
--
-- myLayout = BO.lessBorders BO.OnlyFloat $ tiled ||| Mirror tiled ||| (BO.noBorders Full)
myLayout = BO.lessBorders BO.OnlyFloat $ TL.toggleLayouts (BO.noBorders Full) $ avoidStruts (tiled ||| Mirror tiled)
  where
     -- default tiling algorithm partitions the screen into two panes
     tiled   = Tall nmaster delta ratio

     -- The default number of windows in the master pane
     nmaster = 1

     -- Default proportion of screen occupied by master pane
     ratio   = 1/2

     -- Percent of screen to increment by when resizing panes
     delta   = 3/100

------------------------------------------------------------------------
-- Window rules:

-- Execute arbitrary actions and WindowSet manipulations when managing
-- a new window. You can use this to, for example, always float a
-- particular program, or have a client always appear on a particular
-- workspace.
--
-- To find the property name associated with a program, use
-- > xprop | grep WM_CLASS
-- and click on the client you're interested in.
--
-- To match on the WM_NAME, you can use 'title' in the same way that
-- 'className' and 'resource' are used below.
--
myManageHook = composeAll
    [ className =? "MPlayer"        --> doFloat
    -- , className =? "Gimp"           --> doFloat
    , resource  =? "desktop_window" --> doIgnore
    , resource  =? "kdesktop"       --> doIgnore 
    , insertPosition Below Newer]

------------------------------------------------------------------------
-- Event handling

-- * EwmhDesktops users should change this to ewmhDesktopsEventHook
--
-- Defines a custom handler function for X Events. The function should
-- return (All True) if the default handler is to be run afterwards. To
-- combine event hooks use mappend or mconcat from Data.Monoid.
--
myEventHook = serverModeEventHook

------------------------------------------------------------------------
-- Status bars and logging

-- Perform an arbitrary action on each internal state change or X event.
-- See the 'XMonad.Hooks.DynamicLog' extension for examples.
--
-- myLogHook = return ()
myLogHook h = dynamicLogWithPP xmobarPP
    { ppOutput = hPutStrLn h
    , ppTitle = xmobarColor "green" "" . shorten 50
    }

------------------------------------------------------------------------
-- Startup hook

-- Perform an arbitrary action each time xmonad starts or is restarted
-- with mod-q.  Used by, e.g., XMonad.Layout.PerWorkspace to initialize
-- per-workspace layout choices.
--
-- By default, do nothing.
myStartupHook = do
        spawnNOnOnce 1 "0" "xrandr --output DP-3 --left-of HDMI-1"
        spawnNOnOnce 1 "0" "setxkbmap br"
        spawnNOnOnce 1 "0" "xsetroot -cursor_name left_ptr"
        spawnNOnOnce 1 "0" "~/.config/xmonad/scripts/wallpaper.sh"
        spawnNOnOnce 1 "0" "picom --config ~/.config/picom/picom.conf"
        spawnNOnOnce 1 "0" "flameshot"
        spawnNOnOnce 1 "0" "dunst"
        spawnNOnOnce 1 "0" "xclip"

------------------------------------------------------------------------
-- Now run xmonad with all the defaults we set up.

-- Run xmonad with the settings you specify. No need to modify this.
--

main = do 
        xmproc <- spawnPipe "~/.local/bin/xmobar ~/.config/xmonad/xmobarrrc"

        xmonad . ewmhFullscreen . ewmh . Hacks.javaHack $ docks $ dynamicProjects projects defaults {logHook = myLogHook xmproc}


-- A structure containing your configuration settings, overriding
-- fields in the default config. Any you don't override, will
-- use the defaults defined in xmonad/XMonad/Config.hs
--
-- No need to modify this.
--
defaults = def {
      -- simple stuff
        terminal           = myTerminal,
        focusFollowsMouse  = myFocusFollowsMouse,
        clickJustFocuses   = myClickJustFocuses,
        borderWidth        = myBorderWidth,
        modMask            = myModMask,
        workspaces         = myWorkspaces,
        normalBorderColor  = myNormalBorderColor,
        focusedBorderColor = myFocusedBorderColor,

      -- key bindings
        keys               = myKeys,
        mouseBindings      = myMouseBindings,

      -- hooks, layouts
        layoutHook         = myLayout,
        manageHook         = myManageHook,
        handleEventHook    = myEventHook,
        -- logHook            = myLogHook,
        startupHook        = myStartupHook
    }
