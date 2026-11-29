Feature: IMAP reply drafts are linked to their parent

  Background:
    Given there exists an account with username "[user:user1]" and password "password"
    And there exists an account with username "[user:user2]" and password "password"
    Then it succeeds
    When bridge starts
    And the user logs in with username "[user:user1]" and password "password"
    And user "[user:user1]" finishes syncing
    And user "[user:user1]" connects and authenticates SMTP client "1"
    Then it succeeds
    When SMTP client "1" sends the following message from "[user:user1]@[domain]" to "[user:user2]@[domain]":
      """
      From: Bridge Test <[user:user1]@[domain]>
      To: Internal Bridge <[user:user2]@[domain]>
      Subject: Please Reply
      Message-ID: <parent@protonmail.ch>

      hello

      """
    Then it succeeds
    When the user logs in with username "[user:user2]" and password "password"
    And user "[user:user2]" finishes syncing
    And user "[user:user2]" connects and authenticates IMAP client "2"
    Then IMAP client "2" eventually sees the following messages in "INBOX":
      | from                  | subject      | message-id             |
      | [user:user1]@[domain] | Please Reply | <parent@protonmail.ch> |

  Scenario: Reply draft appended over IMAP is linked to its parent
    When IMAP client "2" appends the following message to "Drafts":
      """
      From: Internal Bridge <[user:user2]@[domain]>
      To: Bridge Test <[user:user1]@[domain]>
      Subject: Re: Please Reply
      In-Reply-To: <parent@protonmail.ch>
      References: <parent@protonmail.ch>
      Content-Type: text/plain

      Heya

      """
    Then it succeeds
    And IMAP client "2" eventually sees the following messages in "Drafts":
      | subject          | in-reply-to            | references             |
      | Re: Please Reply | <parent@protonmail.ch> | <parent@protonmail.ch> |

  Scenario: Reply draft whose parent is unknown is still created
    When IMAP client "2" appends the following message to "Drafts":
      """
      From: Internal Bridge <[user:user2]@[domain]>
      To: Bridge Test <[user:user1]@[domain]>
      Subject: Re: Nobody
      In-Reply-To: <nobody@example.com>
      References: <nobody@example.com>
      Content-Type: text/plain

      Heya

      """
    Then it succeeds
    And IMAP client "2" eventually sees the following messages in "Drafts":
      | subject    |
      | Re: Nobody |
