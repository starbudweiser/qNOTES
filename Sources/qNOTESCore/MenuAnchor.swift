import CoreGraphics

/// Où ouvrir le volet et le menu sous l'icône de la barre de menus (coordonnées AppKit, origine en bas à gauche).
///
/// Avec plusieurs écrans, macOS peut afficher l'icône à un endroit et laisser sa fenêtre ailleurs (constaté sous
/// macOS 27 : plus de 1 000 points d'écart après un passage par la barre d'un second écran). Au moment d'un clic,
/// le curseur est sur l'icône affichée : s'il est hors de la fenêtre connue, c'est lui qui fait foi.
public struct MenuAnchor {
    /// Dernière position périmée rencontrée, et celle qui l'a remplacée : sert aux ouvertures sans clic (raccourci, menu).
    private var correction: (stale: CGRect, real: CGRect)?

    public init() {}

    /// - Parameters:
    ///   - known: rectangle de l'icône d'après sa fenêtre.
    ///   - click: position du curseur si l'ouverture vient d'un clic sur l'icône, sinon nil.
    ///   - barBottom: bas de la barre de menus de l'écran cliqué.
    public mutating func resolve(known: CGRect, click: CGPoint?, barBottom: CGFloat) -> CGRect {
        guard let click else {
            if let correction, correction.stale == known { return correction.real }
            return known
        }
        let tolerance: CGFloat = 4
        if known.insetBy(dx: -tolerance, dy: -tolerance).contains(click) {
            correction = nil
            return known
        }
        let real = CGRect(x: click.x - known.width / 2, y: barBottom, width: known.width, height: known.height)
        correction = (known, real)
        return real
    }
}
