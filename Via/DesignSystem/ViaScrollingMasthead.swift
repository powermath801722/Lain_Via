//
//  ViaScrollingMasthead.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  The navigation bar behaves as Safari's does: it slides away once the
//  reader scrolls a little way down a page, and comes back the moment they
//  scroll up — anywhere on the page, not only at the top. It always shows at
//  the top of a page, on pages too short to scroll, and whenever a page
//  appears, so the back button (the system's, or the tab's "Home") is there
//  whenever the bar is. A swipe from the leading edge goes back a page with
//  the bar shown or hidden.
//
//  Applied once, through the page containers — `viaScreenBackground()`, which
//  every scrolling page and `FormationPage` put on their scroll view, and
//  `viaListBackground()` for lists and forms — so every page behaves alike.
//

import SwiftUI
import UIKit

extension View {
    /// Hides the navigation bar while the reader scrolls down this view's
    /// scroll view, and shows it again on any scroll up. Apply it to the
    /// scroll view, list, or form itself.
    func viaHidesNavigationBarOnScroll() -> some View {
        modifier(HidesNavigationBarOnScroll())
    }
}

private struct HidesNavigationBarOnScroll: ViewModifier {
    /// How far down the page the reader must be before the bar can hide: a
    /// nudge at the top never takes it away.
    private static let threshold: CGFloat = 32
    /// Where a swipe back must start while the bar is hidden, and how far
    /// it must carry.
    private static let edgeWidth: CGFloat = 18
    private static let backDistance: CGFloat = 70
    /// Movement smaller than this is jitter, not a change of direction.
    private static let jitter: CGFloat = 2
    /// Pages with less room to scroll than this keep their bar: hiding it
    /// would give a short page its whole length back and bounce it straight
    /// back to the top.
    private static let minimumScrollRange: CGFloat = 160

    @State private var isHidden = false
    /// A programmatic scroll — a jump to a section — never moves the bar.
    /// Lists don't report their phase, so the rest counts as the reader's.
    @State private var isProgrammaticScroll = false

    /// The stack the page sits in, found once it is on screen.
    @State private var stack = StackReference()

    @Environment(\.viaReduceMotion) private var reduceMotion
    /// True while a search field on the page is in use: the field lives in
    /// the bar, so the bar stays.
    @Environment(\.isSearching) private var isSearching

    func body(content: Content) -> some View {
        content
            .onScrollPhaseChange { _, phase in
                isProgrammaticScroll = phase == .animating
            }
            .onScrollGeometryChange(for: Position.self) { geometry in
                // Clamped to the scrollable range, so rubber-banding at either
                // end never reads as a change of direction.
                let offset = geometry.contentOffset.y + geometry.contentInsets.top
                let maximum = max(geometry.contentSize.height + geometry.contentInsets.top + geometry.contentInsets.bottom - geometry.containerSize.height, 0)
                return Position(offset: min(max(offset, 0), maximum), topInset: geometry.contentInsets.top, range: maximum)
            } action: { old, new in
                // The bar itself coming or going moves the top inset; that is
                // not the reader scrolling.
                guard old.topInset == new.topInset else { return }
                if new.offset < Self.threshold || new.range < Self.minimumScrollRange {
                    setHidden(false)
                } else if !isProgrammaticScroll, !isSearching {
                    let delta = new.offset - old.offset
                    if delta > Self.jitter {
                        setHidden(true)
                    } else if delta < -Self.jitter {
                        setHidden(false)
                    }
                }
            }
            .onChange(of: isSearching) { _, searching in
                if searching { setHidden(false) }
            }
            // A page the reader returns to, or a tab they switch back to,
            // opens with its bar and back button showing.
            .onAppear { isHidden = false }
            .toolbarVisibility(isHidden ? .hidden : .visible, for: .navigationBar)
            // With the bar away, a strip of glass stays behind the status bar,
            // as in Safari, so the clock never sits on the page's words.
            .overlay(alignment: .top) {
                if isHidden {
                    Color.clear
                        .frame(height: 0)
                        .background(.bar, ignoresSafeAreaEdges: .top)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                        .transition(.opacity)
                }
            }
            // The system's swipe back takes no touches while its bar is
            // hidden, so a drag that starts at the leading edge stands in for
            // it until the bar returns — alongside the page's own scrolling,
            // never instead of it. The way back is always a swipe away.
            .simultaneousGesture(edgeSwipeBack, including: isHidden ? .all : .subviews)
            .background { StackFinder(stack: stack).frame(width: 0, height: 0) }
    }

    /// A swipe from the leading edge, mostly sideways and far enough to mean
    /// it, goes back a page.
    private var edgeSwipeBack: some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .global)
            .onEnded { drag in
                let travel = max(drag.translation.width, drag.predictedEndTranslation.width)
                if drag.startLocation.x <= Self.edgeWidth,
                   travel > Self.backDistance,
                   abs(drag.translation.height) < drag.translation.width {
                    stack.popIfPushed()
                }
            }
    }

    private func setHidden(_ hidden: Bool) {
        guard hidden != isHidden else { return }
        if reduceMotion {
            isHidden = hidden
        } else {
            withAnimation(.easeInOut(duration: ViaMotion.mastheadSlide)) { isHidden = hidden }
        }
    }

    private struct Position: Equatable {
        var offset: CGFloat
        var topInset: CGFloat
        /// How far the page can scroll in all.
        var range: CGFloat
    }
}

// MARK: - Edge swipe back

/// The navigation controller a page sits in.
@MainActor
private final class StackReference {
    weak var navigation: UINavigationController?

    /// Goes back one page, if the page was pushed; a tab's first screen or a
    /// sheet's stays where it is.
    func popIfPushed() {
        guard let navigation, navigation.viewControllers.count > 1,
              navigation.transitionCoordinator == nil else { return }
        navigation.popViewController(animated: true)
    }
}

/// Finds the navigation controller around the page once it is on screen.
private struct StackFinder: UIViewRepresentable {
    let stack: StackReference

    func makeUIView(context: Context) -> FinderView { FinderView(stack: stack) }
    func updateUIView(_ uiView: FinderView, context: Context) {}

    final class FinderView: UIView {
        let stack: StackReference

        init(stack: StackReference) {
            self.stack = stack
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            // After the stack has finished placing the page.
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.stack.navigation = self.navigationController
            }
        }

        private var navigationController: UINavigationController? {
            var responder: UIResponder? = self
            while let next = responder?.next {
                if let controller = next as? UIViewController, let navigation = controller.navigationController {
                    return navigation
                }
                responder = next
            }
            return nil
        }
    }
}
