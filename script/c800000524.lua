local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0)) e:SetCategory(CATEGORY_DRAW) e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE) e:SetCountLimit(1,id) e:SetCondition(s.con) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
 aux.GlobalCheck(s,function()
 local ge=Effect.CreateEffect(c) ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) ge:SetCode(EVENT_ATTACK_ANNOUNCE)
 ge:SetOperation(s.track) Duel.RegisterEffect(ge,0)
 end)
end
function s.con(e,tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)<=1 end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToGraveAsCost() end
 Duel.SendtoGrave(c,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,2) and Duel.IsPlayerCanDraw(1-tp,2) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,PLAYER_ALL,2)
end
function s.track(e,tp,eg)
 local c=eg:GetFirst() if not c then return end
 local p=c:GetControler() local fid=c:GetFieldID()
 if Duel.GetFlagEffect(p,id)>0 and Duel.GetFlagEffectLabel(p,id)~=fid then Duel.SetFlagEffectLabel(p,id,0)
 elseif Duel.GetFlagEffect(p,id)==0 then Duel.RegisterFlagEffect(p,id,RESET_PHASE|PHASE_END,0,1,fid) end
end
function s.op(e,tp)
 local c=e:GetHandler()
 local e1=Effect.CreateEffect(c) e1:SetType(EFFECT_TYPE_FIELD) e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetCode(EFFECT_CANNOT_SUMMON) e1:SetTargetRange(1,0) e1:SetTarget(function(e,tc) return not tc:IsRace(RACE_WYRM) end)
 e1:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(e1,tp)
 local e2=e1:Clone() e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON) e2:SetTarget(function(e,tc,p,st,pos) return not tc:IsRace(RACE_WYRM) and (not pos or pos&POS_FACEUP~=0) end) Duel.RegisterEffect(e2,tp)
 local e3=Effect.CreateEffect(c) e3:SetType(EFFECT_TYPE_FIELD) e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 e3:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE) e3:SetTargetRange(LOCATION_MZONE,0)
 e3:SetTarget(function(e,tc) return Duel.GetFlagEffect(tp,id)>0 and tc:GetFieldID()~=Duel.GetFlagEffectLabel(tp,id) end)
 e3:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(e3,tp)
 Duel.Draw(tp,2,REASON_EFFECT) Duel.Draw(1-tp,2,REASON_EFFECT)
end
