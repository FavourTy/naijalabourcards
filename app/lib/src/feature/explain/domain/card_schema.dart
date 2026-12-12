const Map<String, Object?> kCardSchema = {
  'type': 'object',
  'additionalProperties': false,
  'required': [
    'id',
    'suit_number',
    'language',
    'parties',
    'what_they_asked_for',
    'outcome',
    'worker_side',
    'decision',
    'amount_awarded',
    'reasons',
    'what_it_means',
    'source_quotes',
  ],
  'properties': {
    'id': {'type': 'string', 'maxLength': 20},
    'suit_number': {'type': 'string', 'maxLength': 40},
    'language': {
      'type': 'string',
      'enum': ['en'],
    },
    'parties': {
      'type': 'object',
      'additionalProperties': false,
      'required': ['claimant', 'defendant'],
      'properties': {
        'claimant': {'type': 'string', 'maxLength': 200},
        'defendant': {'type': 'string', 'maxLength': 250},
      },
    },
    'what_they_asked_for': {
      'type': 'array',
      'minItems': 1,
      'maxItems': 6,
      'items': {'type': 'string', 'maxLength': 220},
    },
    'outcome': {
      'type': 'string',
      'enum': [
        'claimant_won',
        'claimant_partly_won',
        'claimant_lost',
        'case_struck_out',
        'objection_upheld',
        'other',
      ],
    },
    'worker_side': {
      'type': 'string',
      'enum': ['claimant', 'defendant', 'none'],
    },
    'decision': {'type': 'string', 'maxLength': 450},
    'amount_awarded': {'type': 'string', 'maxLength': 300},
    'reasons': {
      'type': 'array',
      'minItems': 3,
      'maxItems': 3,
      'items': {'type': 'string', 'maxLength': 350},
    },
    'what_it_means': {'type': 'string', 'maxLength': 400},
    'source_quotes': {
      'type': 'object',
      'additionalProperties': false,
      'required': ['decision', 'amount_awarded'],
      'properties': {
        'decision': {'type': 'string', 'maxLength': 400},
        'amount_awarded': {'type': 'string', 'maxLength': 400},
      },
    },
  },
};
