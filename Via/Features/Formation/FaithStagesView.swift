//
//  FaithStagesView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Learn › Growing in faith, age by age: a guide for parents and catechists.
//  Free, like everything to do with prayer and the sacraments.
//

import SwiftUI

struct FaithStagesView: View {
    @State private var stage: FaithStage = .littleOnes

    var body: some View {
        FormationPage(title: "Age by age") {
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                Text("For parents and catechists").viaEyebrow()
                Text("Growing in faith, age by age").viaDisplay()
                Text("Where a child might begin with prayer, Scripture, the Mass, and the Church’s teaching — stage by stage, sacrament by sacrament. These stages follow the most common path in the Latin Church; many children’s paths differ, and every one is welcome. Readiness, not ratings: nothing is locked, and you decide.")
                    .viaSupporting()
            }

            StudyStatusNote()

            Picker("Stage", selection: $stage) {
                ForEach(FaithStage.allCases) { stage in
                    Text(stage.title).tag(stage)
                }
            }
            .pickerStyle(.menu)
            .accessibilityIdentifier("stages.picker")

            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                Label(stage.title, systemImage: stage.symbolName)
                    .font(.system(.title2, design: .serif))
                Text(stage.ages).font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
                Label(FaithStage.agesAreSuggestions, systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(stage.milestone).viaSupporting()
            }

            section("Prayer", items: stage.prayer, symbol: "hands.and.sparkles")
            section("Scripture", items: stage.scripture, symbol: "book")
            section("The Mass", items: stage.mass, symbol: "building.columns")
            section("The Church’s teaching", items: stage.teaching, symbol: "text.book.closed")
            section("In Via", items: stage.inVia, symbol: "sparkles")

            StudyBlock(eyebrow: "Every child’s path", title: "Not every child follows this order", tint: ViaColors.brass) {
                StudyBulletList(items: FaithStage.otherPaths, tint: ViaColors.brass)
            }

            StudyBlock(eyebrow: "How to use this guide", title: "Readiness, not ratings", tint: ViaColors.brass) {
                StudyBulletList(items: FaithStage.principles, tint: ViaColors.brass)
            }

            StudyBlock(eyebrow: "Read the sources", title: "Where this comes from", tint: ViaColors.brass) {
                StudySourcesList(sources: FaithStage.sources, tint: ViaColors.brass)
            }
        }
    }

    private func section(_ title: LocalizedStringResource, items: [String], symbol: String) -> some View {
        StudyBlock(eyebrow: nil, title: title, tint: ViaColors.accent) {
            StudyBulletList(items: items, tint: ViaColors.accent)
        }
    }
}

#Preview {
    NavigationStack { FaithStagesView() }
}
