function Create(self)
	self.pullTimer = Timer();
	self.loaded = false;
	self.rotFactor = math.pi;
	self.OrgSupportOffset = self.SupportOffset;
	
	self.cockSound = CreateSoundContainer("Ronin Model 590 Cock Sound", "Ronin.rte");
end

function OnFire(self)
	self.shell = CreateMOSParticle("Base.rte/Shell");
	self.loaded = false;
	self.playedSound = false;
	self.rotFactor = math.pi;
end

function ThreadedUpdate(self)
	if self:IsBeingHeld() and not self.loaded and not self:IsEmpty() and not self.reloadCycle then
		if self.pullTimer:IsPastSimMS(15000/self.RateOfFire) then
			if not self.playedSound then
				--self.cockSound:Play(self.Pos);	--TODO: Separate the cocking sound from FireSound
				self.playedSound = true;
			end
			if self.shell then
				self.shell.Pos = self.EjectionPos;
				self.shell.Vel = self.Vel + Vector(-6 * self.FlipFactor, -4):RadRotate(self.RotAngle);
				self.shell.Team = self.Team;
				self:RequestSyncedUpdate();
			end
			if self.Frame ~= 1 then
				self.Frame = 1;
				self.SupportOffset = self.OrgSupportOffset + Vector(-3, 1);
			end
			local rotTotal = math.sin(self.rotFactor) * 0.2;
			self.InheritedRotAngleOffset = rotTotal;
			local jointOffset = Vector(self.JointOffset.X * self.FlipFactor, self.JointOffset.Y):RadRotate(self.RotAngle);
			self.Pos = self.Pos - jointOffset + Vector(jointOffset.X, jointOffset.Y):RadRotate(-rotTotal * self.FlipFactor);
			self.rotFactor = self.rotFactor - math.pi * 0.0005 * self.RateOfFire;
		end
		
		if self.rotFactor <= 0 then
			self.loaded = true;
			self.Frame = 0;
			self.SupportOffset = self.OrgSupportOffset;
			self.rotFactor = 0;
		end
	else
		self.pullTimer:Reset();
	end
end

function SyncedUpdate(self)
	if self.shell then
		MovableMan:AddParticle(self.shell);
		self.shell = nil;
	end
end
