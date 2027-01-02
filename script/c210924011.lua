--Silent Ceremony
local s,id=GetID()
Duel.LoadScript("legacy-silent-text.lua")
local PROTECTED=EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CANNOT_NEGATE|EFFECT_FLAG_CANNOT_INACTIVATE
local LV3,LV5,LV4=1995985,74388798,73665146
s.listed_names={210924012}
s.listed_series={0xe7,0xe8}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetProperty(PROTECTED)
 e1:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e1)
 -- Grant the native stock level-up operation during the opposite Standby Phase.
 for _,code in ipairs({LV3,LV5,LV4}) do
  local e2=Effect.CreateEffect(c)
  e2:SetDescription(aux.Stringid(code,0))
  e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
  e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
  e2:SetRange(LOCATION_MZONE)
  e2:SetCode(EVENT_PHASE|PHASE_STANDBY)
  e2:SetCondition(s.phasecon)
  e2:SetCost(Cost.SelfToGrave)
  e2:SetTarget(s.phasetg)
  e2:SetOperation(s.phaseop)
  local e3=Effect.CreateEffect(c)
  e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_GRANT)
  e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e3:SetRange(LOCATION_FZONE)
  e3:SetTargetRange(LOCATION_MZONE,0)
  e3:SetTarget(function(e,tc) return tc:IsFaceup() and tc:GetOriginalCodeRule()==code end)
  e3:SetLabelObject(e2)
  c:RegisterEffect(e3)
 end
 -- Suppress only those stock effects on the controller's own Standby Phase.
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD)
 e4:SetCode(EFFECT_CANNOT_ACTIVATE)
 e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CANNOT_DISABLE)
 e4:SetRange(LOCATION_FZONE)
 e4:SetTargetRange(1,0)
 e4:SetValue(s.block)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetCategory(CATEGORY_TOKEN|CATEGORY_SPECIAL_SUMMON)
 e5:SetType(EFFECT_TYPE_IGNITION)
 e5:SetProperty(PROTECTED)
 e5:SetRange(LOCATION_FZONE)
 e5:SetCost(s.cost)
 e5:SetTarget(s.target)
 e5:SetOperation(s.operation)
 c:RegisterEffect(e5)
 local e6=Effect.CreateEffect(c)
 e6:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e6:SetProperty(PROTECTED)
 e6:SetRange(LOCATION_FZONE)
 e6:SetCode(EVENT_ATTACK_ANNOUNCE)
 e6:SetHintTiming(TIMING_BATTLE_PHASE)
 e6:SetCountLimit(1)
 e6:SetCondition(s.cpcon)
 e6:SetCost(s.cpcost)
 e6:SetTarget(s.cptg)
 e6:SetOperation(s.cpop)
 c:RegisterEffect(e6)
end
function s.lvcode(tc)
 local code=tc:GetOriginalCodeRule()
 if code==LV3 or code==LV5 or code==LV4 then return code end
end
function s.block(e,re,tp)
 if Duel.GetTurnPlayer()~=tp or re:GetCode()~=(EVENT_PHASE|PHASE_STANDBY) then return false end
 local tc=re:GetHandler()
 local code=s.lvcode(tc)
 return code and tc:IsLocation(LOCATION_MZONE) and tc:IsControler(tp)
  and re:GetCondition()==tc:GetMetatable(code).spcon
end
function s.phasecon(e,tp)
 if Duel.GetTurnPlayer()==tp then return false end
 local tc=e:GetHandler()
 local code=s.lvcode(tc)
 if code==LV3 then return tc:GetFlagEffect(code)==0
 elseif code==LV5 then return tc:GetFlagEffect(code)~=0
 elseif code==LV4 then return tc:GetCounter(COUNTER_SPELL)==5 end
 return false
end
function s.phasetg(e,tp,eg,ep,ev,re,r,rp,chk)
 local tc=e:GetHandler()
 local mt=tc:GetMetatable(s.lvcode(tc))
 return mt.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
end
function s.phaseop(e,tp,eg,ep,ev,re,r,rp)
 local tc=e:GetHandler()
 local mt=tc:GetMetatable(s.lvcode(tc))
 return mt.spop(e,tp,eg,ep,ev,re,r,rp)
end
function s.usedrace(tp,race)
 for _,v in ipairs({Duel.GetFlagEffectLabel(tp,id)}) do if v==race then return true end end
 return false
end
function s.costfilter(c,tp)
 local race=c:GetRace()
 return c:IsMonster() and SilentArchiveText.Archetype(c) and not c:IsPublic()
  and not s.usedrace(tp,race)
  and Duel.IsPlayerCanSpecialSummonMonster(tp,210924012,0,TYPE_TOKEN|TYPE_MONSTER|TYPE_NORMAL,1000,1000,4,race,ATTRIBUTE_LIGHT)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil,tp) end
 local tc=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,nil,tp):GetFirst()
 local race=tc:GetRace()
 Duel.ConfirmCards(1-tp,tc)
 Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1,race)
 e:SetLabel(race)
 e:SetLabelObject(tc)
 Duel.SetTargetCard(tc)
 Duel.ShuffleHand(tp)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
 Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
end
function s.named(c,tc,e,tp)
 local mt=tc:GetMetatable()
 return c:IsMonster() and not c:IsCode(tc:GetCode()) and mt.listed_names
  and c:IsCode(table.unpack(mt.listed_names)) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local tc=e:GetLabelObject()
 local race=e:GetLabel()
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not Duel.IsPlayerCanSpecialSummonMonster(tp,210924012,0,TYPE_TOKEN|TYPE_MONSTER|TYPE_NORMAL,1000,1000,4,race,ATTRIBUTE_LIGHT) then return end
 local token=Duel.CreateToken(tp,210924012)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_RACE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetValue(race)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD&~RESET_TOFIELD)
 token:RegisterEffect(e1,true)
 if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 if tc and tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_HAND) and tc:IsControler(tp) and tc:IsAbleToGrave()
  and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(s.named,tp,LOCATION_HAND|LOCATION_DECK,0,1,tc,tc,e,tp)
  and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  if Duel.SendtoGrave(tc,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_GRAVE) then return end
  local g=Duel.SelectMatchingCard(tp,s.named,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,tc,tc,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP) end
 end
end
function s.cpcon(e,tp)
 local tc=Duel.GetAttacker()
 if tc and tc:IsControler(1-tp) then tc=Duel.GetAttackTarget() end
 return tc and tc:IsFaceup() and tc:IsControler(tp) and SilentArchiveText.Archetype(tc)
end
function s.cpfilter(c)
 return c:IsType(TYPE_QUICKPLAY) and SilentArchiveText.Spell(c) and c:IsAbleToGraveAsCost()
  and c:CheckActivateEffect(false,true,false)~=nil
end
function s.cpcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local tc=Duel.SelectMatchingCard(tp,s.cpfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
 if not tc then return end
 local te,ceg,cep,cev,cre,cr,crp=tc:CheckActivateEffect(false,true,true)
 if not te then return end
 e:SetLabelObject(te)
 Duel.SendtoGrave(tc,REASON_COST)
 e:SetProperty(te:GetProperty()|PROTECTED)
 e:SetCategory(te:GetCategory())
 -- All eligible archived/stock Quick-Play spells have no activation cost of their own.
 local tg=te:GetTarget()
 if tg then tg(e,tp,ceg,cep,cev,cre,cr,crp,1) end
end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cpfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local te=e:GetLabelObject()
 if not te then return end
 local op=te:GetOperation()
 if op then op(e,tp,eg,ep,ev,re,r,rp) end
end
