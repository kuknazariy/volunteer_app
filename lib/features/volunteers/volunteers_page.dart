import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/widgets.dart';
import 'data/volunteer.dart';
import 'state/volunteers_provider.dart';
import 'volunteer_page.dart';

/// Вкладка Volunteers: сітка карток (GridView) у CustomScrollView із пошуком і фільтром ролі.
class VolunteersPage extends StatelessWidget {
  const VolunteersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pad = isWide(context) ? 32.0 : 16.0;
    return Consumer<VolunteersProvider>(builder: (context, p, _) {
      if (p.loading && p.all.isEmpty) return const LoadingView();
      if (p.error != null && p.all.isEmpty) return ErrorView(message: p.error!, onRetry: () => p.load(force: true));
      final items = p.visible;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: CustomScrollView(slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pad, pad, pad, 0),
              sliver: SliverToBoxAdapter(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const H1('Volunteers'),
                  gap8,
                  Muted('${p.all.length} people in your community'),
                  gap16,
                  TextField(onChanged: p.setQuery, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Find a volunteer')),
                  gap16,
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final r in ['All roles', ...kRoles])
                      ChoiceChip(
                        label: Text(r),
                        selected: p.role == r,
                        selectedColor: kGreen,
                        showCheckmark: false,
                        labelStyle: TextStyle(color: p.role == r ? Colors.white : kDark),
                        onSelected: (_) => p.setRole(r),
                      ),
                  ]),
                  gap16,
                ]),
              ),
            ),
            if (items.isEmpty)
              const SliverToBoxAdapter(child: EmptyView(text: 'No volunteers match your filters.'))
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 320, mainAxisExtent: 150, crossAxisSpacing: 12, mainAxisSpacing: 12),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final v = items[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.push(context, MaterialPageRoute(settings: const RouteSettings(name: 'volunteer_details'), builder: (_) => VolunteerPage(volunteerId: v.id))),
                      child: AppCard(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [Avatar(v.initials, r: 22), const SizedBox(width: 12), Expanded(child: Text(v.name, style: const TextStyle(fontWeight: FontWeight.w700, color: kDark), overflow: TextOverflow.ellipsis))]),
                          const SizedBox(height: 8),
                          Text(v.email, style: const TextStyle(fontSize: 12, color: kMuted), overflow: TextOverflow.ellipsis),
                          const Spacer(),
                          Wrap(spacing: 6, children: [Tag(v.role), Tag(v.status, bg: v.status == 'Attended' ? const Color(0xFFE3ECF6) : Colors.white, fg: v.status == 'Attended' ? const Color(0xFF2B5C8A) : kGreen)]),
                        ]),
                      ),
                    );
                  },
                ),
              ),
          ]),
        ),
      );
    });
  }
}
