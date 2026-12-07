function Create(self)
	self.setAngle = 0;
	self.tilt = 0.2;
	self.shellsToEject = 0;

	self.ejectSound = CreateSoundContainer("Double-Barrel Shotgun Eject Sound", "Ronin.rte");
end

function OnFire(self)
	self.setAngle = self.setAngle + self.tilt;
	self.shellsToEject = self.shellsToEject + 1;
end

function ThreadedUpdate(self)
	if self:IsBeingHeld() then
		if self.setAngle > 0 then
			self.setAngle = self.setAngle - 0.0001 * self.RateOfFire;
			if self.setAngle < 0 then
				self.setAngle = 0;
			end
		end
		self.InheritedRotAngleOffset = self.setAngle;
		local jointOffset = Vector(self.JointOffset.X * self.FlipFactor, self.JointOffset.Y):RadRotate(self.RotAngle);
		self.Pos = self.Pos - jointOffset + Vector(jointOffset.X, jointOffset.Y):RadRotate(-self.setAngle * self.FlipFactor);

		if self.Magazine then
			self.Frame = 0;
		elseif self:IsReloading() then
			if self.ReloadProgress > 0.3 then
				if self.Frame ~= 1 then
					self.ejectSound:Play(self.Pos);
					self.Frame = 1;
				end
				if self.shellsToEject > 0 then
					self:RequestSyncedUpdate();
				end
			end
		end
	end
end

function SyncedUpdate(self)
	if self.shellsToEject > 0 then
		for i = 1, self.shellsToEject do
			local shell = CreateMOSParticle("Base.rte/Shell");
			shell.Pos = self.Pos;
			shell.Vel = self.Vel + Vector(-6 * self.FlipFactor, -3):RadRotate(self.RotAngle):DegRotate(math.random(-7, 7)) * RangeRand(0.7, 1);
			MovableMan:AddParticle(shell);
		end
		self.shellsToEject = 0;
	end
end
