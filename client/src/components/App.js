import React from 'react';
import { BrowserRouter as Router, Route, Routes } from 'react-router-dom';
import OwnerMenu from './OwnerMenu';
import ManufacturerMenu from './ManufacturerMenu';
import SupplyChainMenu from './SupplyChainMenu';
import CustomerMenu from './CustomerMenu';
import DoctorMenu from './DoctorMenu';

function App() {
  return (
    <Router>
      <div>
        <Routes>
          <Route path="/owner" element={<OwnerMenu />} />
          <Route path="/manufacturer" element={<ManufacturerMenu />} />
          <Route path="/supplychain" element={<SupplyChainMenu />} />
          <Route path="/customer" element={<CustomerMenu />} />
          <Route path="/doctor" element={<DoctorMenu />} />
        </Routes>
      </div>
    </Router>
  );
}

export default App;
