# Regression testing

## Incident: Incorrect price type assumption

During local QA testing with the partner profile enabled, the regression suite returned 7 passed and 1 failed.

The test expected the price returned by `/price/MK-II` to be an integer or a float. However, the actual response
contained the string `"1234.56"`.

The application was working correctly, but the test made an incorrect assumption about the API response contract.

## Regression case

Test: `test_partner_response_contract_and_resilience`

The test was updated to verify that:

- The price is returned as a string.
- Its decimal value is exactly 1234.56.
- The response contains a currency.
- An unavailable partner returns HTTP 502.
- The application remains healthy and ready after
  a partner request.

This protects the expected API response contract and helps detect unexpected changes in partner integration.

## Local validation

| Profile | Result | Duration |
|---|---|---|
| Default | 8 passed | 0.78s |
| Partner (before correction) | 7 passed, 1 failed | 1.08s |
| Partner (after correction) | 8 passed | 0.77s |

The test was corrected without changing `app.py`.

## Additional scenarios

- `test_postgres_storage_backend` verifies that the application uses PostgreSQL rather than file storage.

- `test_unsupported_method_does_not_change_counter` verifies that an unsupported POST request returns HTTP 405 without incrementing the visits counter.

Both profiles are executed through a GitHub Actions matrix, with JUnit XML reports uploaded as artifacts.

## Required status checks

The QA matrix produces two checks:

- `qa / qa (default)`
- `qa / qa (partner)`

These are the check names that a branch protection rule would reference if QA were required on pull requests.

Currently, QA runs on pushes after image publication. It gates the release job rather than pull request merging.

Renaming the workflow jobs would change the check names and require the corresponding branch rule to be updated.