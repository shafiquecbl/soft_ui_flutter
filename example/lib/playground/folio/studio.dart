enum Stage {
  todo('To do'),
  active('Active'),
  review('Review'),
  done('Done');

  const Stage(this.label);
  final String label;
  Stage get next => values[(index + 1) % values.length];
}

enum Colleague {
  imani(
    'Imani Reed',
    'Account lead',
    'Client services',
    'Leads client partnerships from the first conversation to the final handoff.',
    'West Studio',
    'Account lead',
    '2023 – present',
  ),
  leo(
    'Leo Park',
    'Design lead',
    'Design',
    'Guides the design team from early sketches through to launch.',
    'Index Works',
    'Senior designer',
    '2022 – 2025',
  ),
  maya(
    'Maya Ortiz',
    'Project manager',
    'Operations',
    'Connects the people, deadlines and decisions behind every delivery.',
    'Outline',
    'Producer',
    '2021 – 2024',
  ),
  ethan(
    'Ethan Brooks',
    'Senior designer',
    'Design',
    'Builds identities and digital experiences for independent brands.',
    'Grain Studio',
    'Designer',
    '2020 – 2024',
  ),
  jun(
    'Jun Lee',
    'Studio coordinator',
    'Operations',
    'Keeps studio schedules, resources and people in sync.',
    'Studio North',
    'Operations associate',
    '2022 – 2025',
  );

  const Colleague(
    this.fullName,
    this.role,
    this.team,
    this.bio,
    this.company,
    this.pastRole,
    this.period,
  );
  final String fullName, role, team, bio, company, pastRole, period;
  String get photo => 'assets/folio/$name.webp';
  String get email => '${name.toLowerCase()}@folio.example';
}

enum Job {
  handoff(
    'Spring campaign handoff',
    'Finalise assets, confirm deliverables and hand off to the client team.',
    'Thu 11 Jun',
    [Colleague.imani, Colleague.leo],
    Stage.active,
    3,
    5,
  ),
  milestones(
    'Update client milestones',
    'Review project timelines and refresh milestones with the account lead.',
    'Fri 12 Jun',
    [Colleague.maya],
    Stage.active,
    1,
    4,
  ),
  summerBrief(
    'Prepare the studio brief',
    'Gather client goals for the summer identity project.',
    'Mon 15 Jun',
    [Colleague.jun],
    Stage.todo,
    0,
    3,
  ),
  audit(
    'Review brand assets',
    'Check type, colour and exports before sending the identity pack.',
    'Thu 11 Jun',
    [Colleague.ethan, Colleague.leo],
    Stage.review,
    4,
    5,
  );

  const Job(
    this.title,
    this.brief,
    this.due,
    this.people,
    this.initial,
    this.completed,
    this.total,
  );
  final String title, brief, due;
  final List<Colleague> people;
  final Stage initial;
  final int completed, total;
}

typedef StudioEvent = ({Job job, String note, String time});
