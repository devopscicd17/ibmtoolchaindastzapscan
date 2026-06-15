from server import app
import unittest


class ServerTestCase(unittest.TestCase):

    def setUp(self):
        self.app = app.test_client()
        self.app.testing = True

    def tearDown(self):
        pass

    def test_root_endpoint(self):
        result = self.app.get('/')
        self.assertEqual(result.status_code, 200)

    def test_index_page_1(self):
        result = self.app.get('/')
        self.assertTrue(b'IBM Cloud Web Starter' in result.data)

    def test_index_page_2(self):
        result = self.app.get('/')
        self.assertTrue(b'Congratulations!' in result.data)

    def test_undefined_endpoint_1(self):
        result = self.app.get('/undefined')
        self.assertTrue(b'IBM Cloud Web Starter' in result.data)

    def test_undefined_endpoint_2(self):
        result = self.app.get('/undefined')
        self.assertTrue(b'404!' in result.data)

    def test_health_endpoint(self):
        result = self.app.get('/health')
        self.assertTrue(b'UP' in result.data)


if __name__ == '__main__':
    unittest.main(verbosity=2)
