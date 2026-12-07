function Create(self)
	self.pullTimer = Timer();
	self.loaded = false;
	self.rotFactor = math.pi;
	self.OrgSupportOffset = self.SupportOffset;

	self.cockSound = CreateSoundContainer("Ronin SPAS 12 Cock Sound", "Ronin.rte");
end

function OnFire(self)
	if self:IsEmpty() then
		self.loaded = false;
		self.playedSound = false;
		self.rotFactor = math.pi;
	end
end

function ThreadedUpdate(self)
	if self:IsBeingHeld() and not self.loaded and not self:IsEmpty() and not self.reloadCycle then
		self:Deactivate();
		if self.pullTimer:IsPastSimMS(30000/self.RateOfFire) then
			if not self.playedSound then
				self.cockSound:Play(self.Pos);
				self.playedSound = true;
			end

			if self.Frame ~= 1 then
				self.IsAnimatedManually = true;
				self.Frame = 1;
				self.SupportOffset = self.OrgSupportOffset + Vector(-3, 1);
			end

			local rotTotal = math.sin(self.rotFactor) * 0.2;
			self.InheritedRotAngleOffset = rotTotal;
			local jointOffset = Vector(self.JointOffset.X * self.FlipFactor, self.JointOffset.Y):RadRotate(self.RotAngle);
			self.Pos = self.Pos - jointOffset + Vector(jointOffset.X, jointOffset.Y):RadRotate(-rotTotal * self.FlipFactor);
			self.rotFactor = self.rotFactor - 0.15;
		end

		if self.rotFactor <= 0 then
			self.loaded = true;
			self.Frame = 0;
			self.IsAnimatedManually = false;
			self.SupportOffset = self.OrgSupportOffset;
			self.rotFactor = 0;
		end
	else
		self.pullTimer:Reset();
	end
end
